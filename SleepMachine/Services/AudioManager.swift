import Foundation
import AVFoundation
import Combine

@MainActor
class AudioManager: NSObject, ObservableObject {
    static let shared = AudioManager()

    @Published var playbackState = PlaybackState()
    @Published var isTimerActive = false

    private var audioEngine = AVAudioEngine()
    private var playerNodes: [UUID: AVAudioPlayerNode] = [:]
    private var audioFiles: [UUID: AVAudioFile] = [:]

    private var timerCancellable: AnyCancellable?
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

        // Auto-start 5-minute timer if not already active
        if !isTimerActive {
            startTimer(duration: 300) // 5 minutes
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

    func startTimer(duration: TimeInterval) {
        playbackState.timerSettings.duration = duration
        playbackState.timerSettings.start()
        isTimerActive = true

        // Schedule timer completion
        timerCancellable = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }

                if self.playbackState.timerSettings.timeRemaining <= 0 {
                    Task { @MainActor in
                        await self.handleTimerCompletion()
                    }
                }
            }

        // Sync to iCloud
        iCloudSyncManager.shared.syncTimerSettings(playbackState.timerSettings)
    }

    func stopTimer() {
        playbackState.timerSettings.stop()
        isTimerActive = false
        timerCancellable?.cancel()
        timerCancellable = nil
        fadeOutTask?.cancel()
    }

    private func handleTimerCompletion() async {
        let fadeOutDuration = playbackState.timerSettings.fadeOutDuration

        if PremiumManager.shared.canAccessFeature(.fadeControls) && fadeOutDuration > 0 {
            await fadeOutAndStop(duration: fadeOutDuration)
        } else {
            stopAll()
        }

        stopTimer()
    }

    private func fadeOutAndStop(duration: TimeInterval) async {
        let steps = 50
        let stepDuration = duration / Double(steps)
        let initialVolume = playbackState.masterVolume

        for step in 0..<steps {
            let volume = initialVolume * Float(steps - step) / Float(steps)
            updateMasterVolume(volume)

            try? await Task.sleep(nanoseconds: UInt64(stepDuration * 1_000_000_000))
        }

        stopAll()
        updateMasterVolume(initialVolume) // Restore volume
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
