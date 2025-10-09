import Foundation
import AVFoundation
import Combine

@MainActor
class AudioManager: NSObject, ObservableObject {
    static let shared = AudioManager()

    @Published var playbackState = PlaybackState()
    @Published var isTimerActive = false
    @Published var shouldShowPremiumUpsell = false

    private var audioEngine = AVAudioEngine()
    private var playerNodes: [UUID: AVAudioPlayerNode] = [:]
    private var audioFiles: [UUID: AVAudioFile] = [:]

    private var timerCancellable: AnyCancellable?
    private var sleepTimerCancellable: AnyCancellable?
    private var fadeOutTask: Task<Void, Never>?

    private override init() {
        super.init()
    }

    // Configure audio session for background playback
    func configureAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [])
            try audioSession.setActive(true)
            print("✅ Audio session configured for background playback")
        } catch {
            print("❌ Failed to configure audio session: \(error)")
        }
    }

    // Play a sound
    func playSound(_ sound: Sound) {
        // Check if we can mix sounds (premium feature)
        let canMix = PremiumManager.shared.canAccessFeature(.soundMixing)

        if !canMix && !playbackState.activeSounds.isEmpty {
            // Stop current sound if mixing not available
            stopAll()
        }

        // Add sound to active sounds
        let activeSound = ActiveSound(sound: sound)
        playbackState.activeSounds.append(activeSound)

        // Setup and play
        setupAudioForSound(activeSound)
        playbackState.status = .playing

        // Start elapsed time timer if not already active
        if !isTimerActive {
            startElapsedTimer()
        }

        // Sync to iCloud
        iCloudSyncManager.shared.syncPlaybackState(sounds: playbackState.activeSounds)
    }

    // Stop a specific sound
    func stopSound(_ activeSound: ActiveSound) {
        guard let index = playbackState.activeSounds.firstIndex(where: { $0.id == activeSound.id }) else {
            return
        }

        // Remove from active sounds
        playbackState.activeSounds.remove(at: index)

        // Stop and remove player node
        if let playerNode = playerNodes[activeSound.id] {
            playerNode.stop()
            audioEngine.detach(playerNode)
            playerNodes.removeValue(forKey: activeSound.id)
            audioFiles.removeValue(forKey: activeSound.id)
        }

        // Update playback status
        if playbackState.activeSounds.isEmpty {
            playbackState.status = .stopped
            stopEngine()
        }

        // Sync to iCloud
        iCloudSyncManager.shared.syncPlaybackState(sounds: playbackState.activeSounds)
    }

    // Stop all sounds
    func stopAll() {
        for activeSound in playbackState.activeSounds {
            if let playerNode = playerNodes[activeSound.id] {
                playerNode.stop()
                audioEngine.detach(playerNode)
            }
        }

        playerNodes.removeAll()
        audioFiles.removeAll()
        playbackState.activeSounds.removeAll()
        playbackState.status = .stopped
        stopEngine()
        stopTimer()

        // Sync to iCloud
        iCloudSyncManager.shared.syncPlaybackState(sounds: [])
    }

    // Pause playback
    func pause() {
        for playerNode in playerNodes.values {
            playerNode.pause()
        }
        playbackState.status = .paused
        audioEngine.pause()
    }

    // Resume playback
    func resume() {
        for playerNode in playerNodes.values {
            playerNode.play()
        }
        playbackState.status = .playing

        do {
            try audioEngine.start()
        } catch {
            print("❌ Failed to start audio engine: \(error)")
        }
    }

    // Update volume for a specific sound
    func updateVolume(for activeSound: ActiveSound, volume: Float) {
        guard let index = playbackState.activeSounds.firstIndex(where: { $0.id == activeSound.id }) else {
            return
        }

        playbackState.activeSounds[index].volume = volume

        // Update player node volume
        if let playerNode = playerNodes[activeSound.id] {
            playerNode.volume = volume * playbackState.masterVolume
        }

        // Sync to iCloud
        iCloudSyncManager.shared.syncVolume(volume: volume)
    }

    // Update master volume
    func updateMasterVolume(_ volume: Float) {
        playbackState.masterVolume = volume

        // Update all player nodes
        for activeSound in playbackState.activeSounds {
            if let playerNode = playerNodes[activeSound.id] {
                playerNode.volume = activeSound.volume * volume
            }
        }

        // Sync to iCloud
        iCloudSyncManager.shared.syncVolume(volume: volume)
    }

    // MARK: - Timer

    func startElapsedTimer() {
        playbackState.timerSettings.start()
        isTimerActive = true

        // Check elapsed time every second
        timerCancellable = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }

                // Check if free tier time limit reached (5 minutes)
                if self.playbackState.timerSettings.hasReachedLimit &&
                   !PremiumManager.shared.isPremium {
                    Task { @MainActor in
                        self.handleTimeLimitReached()
                    }
                }
            }
    }

    func stopTimer() {
        playbackState.timerSettings.stop()
        isTimerActive = false
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    private func handleTimeLimitReached() {
        stopAll()
        shouldShowPremiumUpsell = true
    }

    // MARK: - Sleep Timer

    func setSleepTimer(minutes: Int) {
        playbackState.timerSettings.setSleepTimer(minutes: minutes)
        startSleepTimer()
    }

    func cancelSleepTimer() {
        playbackState.timerSettings.cancelSleepTimer()
        sleepTimerCancellable?.cancel()
        sleepTimerCancellable = nil
    }

    private func startSleepTimer() {
        // Cancel existing sleep timer if any
        sleepTimerCancellable?.cancel()

        // Check sleep timer every second
        sleepTimerCancellable = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }

                if self.playbackState.timerSettings.hasSleepTimerExpired {
                    Task { @MainActor in
                        self.handleSleepTimerExpired()
                    }
                }
            }
    }

    private func handleSleepTimerExpired() {
        // Cancel the timer first
        sleepTimerCancellable?.cancel()
        sleepTimerCancellable = nil
        playbackState.timerSettings.cancelSleepTimer()

        // Fade out and stop
        fadeOutAndStop()
    }

    private func fadeOutAndStop() {
        fadeOutTask?.cancel()
        fadeOutTask = Task { @MainActor in
            let fadeSteps = 20
            let stepDuration = 0.05 // 50ms per step
            let originalVolume = playbackState.masterVolume

            for step in 0..<fadeSteps {
                let progress = Float(step) / Float(fadeSteps)
                let newVolume = originalVolume * (1.0 - progress)
                updateMasterVolume(newVolume)

                try? await Task.sleep(nanoseconds: UInt64(stepDuration * 1_000_000_000))
            }

            // Stop all sounds
            stopAll()

            // Restore original volume
            playbackState.masterVolume = originalVolume
        }
    }

    // MARK: - Private Methods

    private func setupAudioForSound(_ activeSound: ActiveSound) {
        let playerNode = AVAudioPlayerNode()
        audioEngine.attach(playerNode)

        // Load audio file
        guard let audioFile = loadAudioFile(filename: activeSound.sound.filename) else {
            print("❌ Failed to load audio file: \(activeSound.sound.filename)")
            return
        }

        audioFiles[activeSound.id] = audioFile

        // Connect player node to main mixer
        audioEngine.connect(playerNode, to: audioEngine.mainMixerNode, format: audioFile.processingFormat)

        // Set volume
        playerNode.volume = activeSound.volume * playbackState.masterVolume

        // Schedule buffer for looping
        scheduleLoopingBuffer(playerNode: playerNode, audioFile: audioFile)

        // Start engine if needed
        if !audioEngine.isRunning {
            do {
                try audioEngine.start()
            } catch {
                print("❌ Failed to start audio engine: \(error)")
            }
        }

        // Start playing
        playerNode.play()
        playerNodes[activeSound.id] = playerNode
    }

    private func scheduleLoopingBuffer(playerNode: AVAudioPlayerNode, audioFile: AVAudioFile) {
        // Create buffer with correct format and capacity
        guard let buffer = AVAudioPCMBuffer(
            pcmFormat: audioFile.processingFormat,
            frameCapacity: UInt32(audioFile.length)
        ) else {
            print("❌ Failed to create buffer")
            return
        }

        // Read audio file into buffer
        do {
            try audioFile.read(into: buffer)
        } catch {
            print("❌ Failed to read audio file: \(error)")
            return
        }

        // Schedule buffer with looping
        playerNode.scheduleBuffer(buffer, at: nil, options: .loops)
    }

    private func loadAudioFile(filename: String) -> AVAudioFile? {
        // Try different audio formats
        let extensions = ["mp3", "m4a", "wav"]

        for ext in extensions {
            if let url = Bundle.main.url(forResource: filename, withExtension: ext) {
                do {
                    return try AVAudioFile(forReading: url)
                } catch {
                    print("❌ Failed to load \(filename).\(ext): \(error)")
                }
            }
        }

        print("⚠️ Audio file not found: \(filename)")
        return nil
    }

    private func stopEngine() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
    }
}
