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

    // Progressive noise properties
    private var progressiveTimerCancellable: AnyCancellable?
    private var crossfadeTask: Task<Void, Never>?
    private var progressiveSoundIds: Set<UUID> = []
    private var currentCrossfadePhaseIndex: Int?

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
        // Handle progressive mode separately
        if playbackState.isProgressiveModeActive {
            pauseProgressiveNoise()
            return
        }

        for playerNode in playerNodes.values {
            playerNode.pause()
        }
        playbackState.status = .paused
        audioEngine.pause()
    }

    // Resume playback
    func resume() {
        // Handle progressive mode separately
        if playbackState.progressiveNoiseSettings.pausedElapsedTime > 0 {
            resumeProgressiveNoise()
            return
        }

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

    // MARK: - Progressive Noise Mode

    func startProgressiveNoise() {
        // Stop any existing playback
        stopAll()

        // Reset and start progressive settings
        playbackState.progressiveNoiseSettings.stop()
        playbackState.progressiveNoiseSettings.start()

        // Play the first phase sound
        if let firstPhase = playbackState.progressiveNoiseSettings.currentPhase {
            playProgressiveSound(firstPhase.sound)
        }

        // Start the progressive timer
        startProgressiveTimer()
    }

    func stopProgressiveNoise() {
        // Cancel timers and tasks
        progressiveTimerCancellable?.cancel()
        progressiveTimerCancellable = nil
        crossfadeTask?.cancel()
        crossfadeTask = nil
        currentCrossfadePhaseIndex = nil

        // Stop progressive sounds
        for soundId in progressiveSoundIds {
            if let playerNode = playerNodes[soundId] {
                playerNode.stop()
                audioEngine.detach(playerNode)
                playerNodes.removeValue(forKey: soundId)
                audioFiles.removeValue(forKey: soundId)
            }
            playbackState.activeSounds.removeAll { $0.id == soundId }
        }
        progressiveSoundIds.removeAll()

        // Reset progressive settings
        playbackState.progressiveNoiseSettings.stop()

        // Update playback status
        if playbackState.activeSounds.isEmpty {
            playbackState.status = .stopped
            stopEngine()
        }
    }

    func pauseProgressiveNoise() {
        playbackState.progressiveNoiseSettings.pause()
        progressiveTimerCancellable?.cancel()
        progressiveTimerCancellable = nil

        // Pause all progressive sounds
        for soundId in progressiveSoundIds {
            playerNodes[soundId]?.pause()
        }
        playbackState.status = .paused
        audioEngine.pause()
    }

    func resumeProgressiveNoise() {
        playbackState.progressiveNoiseSettings.resume()

        // Resume all progressive sounds
        for soundId in progressiveSoundIds {
            playerNodes[soundId]?.play()
        }
        playbackState.status = .playing

        do {
            try audioEngine.start()
        } catch {
            print("❌ Failed to start audio engine: \(error)")
        }

        // Restart the progressive timer
        startProgressiveTimer()
    }

    private func startProgressiveTimer() {
        progressiveTimerCancellable?.cancel()

        progressiveTimerCancellable = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                Task { @MainActor in
                    self.updateProgressivePlayback()
                }
            }
    }

    private func updateProgressivePlayback() {
        let settings = playbackState.progressiveNoiseSettings

        // Check if complete
        if settings.isComplete {
            fadeOutAndStopProgressive()
            return
        }

        // Check if we need to start a crossfade
        if settings.isInCrossfade,
           let currentPhaseIndex = settings.currentPhaseIndex,
           currentCrossfadePhaseIndex != currentPhaseIndex {
            // Start crossfade to next phase
            currentCrossfadePhaseIndex = currentPhaseIndex
            handleCrossfade()
        }
    }

    private func handleCrossfade() {
        crossfadeTask?.cancel()

        guard let nextPhase = playbackState.progressiveNoiseSettings.nextPhase else { return }

        crossfadeTask = Task { @MainActor in
            // Play the next phase sound at volume 0
            let nextSoundId = playProgressiveSound(nextPhase.sound, initialVolume: 0)
            guard let nextSoundId = nextSoundId else { return }

            // Get the current sound IDs (excluding the new one)
            let outgoingSoundIds = progressiveSoundIds.subtracting([nextSoundId])

            // Crossfade duration: 2 minutes = 120 seconds
            let crossfadeDuration: TimeInterval = ProgressiveNoiseSettings.crossfadeDurationSeconds
            let steps = 60
            let stepDuration = crossfadeDuration / Double(steps)

            for step in 0..<steps {
                guard !Task.isCancelled else { return }

                let progress = Double(step + 1) / Double(steps)

                // Volume curves: cos for outgoing (1→0), sin for incoming (0→1)
                let outgoingVolume = Float(cos(progress * .pi / 2))
                let incomingVolume = Float(sin(progress * .pi / 2))

                // Update outgoing sounds
                for soundId in outgoingSoundIds {
                    if let playerNode = playerNodes[soundId] {
                        playerNode.volume = outgoingVolume * playbackState.masterVolume
                    }
                }

                // Update incoming sound
                if let playerNode = playerNodes[nextSoundId] {
                    playerNode.volume = incomingVolume * playbackState.masterVolume
                }

                try? await Task.sleep(nanoseconds: UInt64(stepDuration * 1_000_000_000))
            }

            // Crossfade complete - remove outgoing sounds
            for soundId in outgoingSoundIds {
                if let playerNode = playerNodes[soundId] {
                    playerNode.stop()
                    audioEngine.detach(playerNode)
                    playerNodes.removeValue(forKey: soundId)
                    audioFiles.removeValue(forKey: soundId)
                }
                playbackState.activeSounds.removeAll { $0.id == soundId }
                progressiveSoundIds.remove(soundId)
            }
        }
    }

    @discardableResult
    private func playProgressiveSound(_ sound: Sound, initialVolume: Float = 1.0) -> UUID? {
        let activeSound = ActiveSound(sound: sound, volume: initialVolume)
        playbackState.activeSounds.append(activeSound)
        progressiveSoundIds.insert(activeSound.id)

        setupAudioForSound(activeSound, initialVolume: initialVolume)
        playbackState.status = .playing

        return activeSound.id
    }

    private func fadeOutAndStopProgressive() {
        crossfadeTask?.cancel()
        crossfadeTask = Task { @MainActor in
            // 3-second fade out
            let fadeSteps = 30
            let stepDuration = 0.1 // 100ms per step
            let originalVolume = playbackState.masterVolume

            for step in 0..<fadeSteps {
                guard !Task.isCancelled else { return }

                let progress = Float(step + 1) / Float(fadeSteps)
                let newVolume = originalVolume * (1.0 - progress)

                // Update only progressive sounds
                for soundId in progressiveSoundIds {
                    if let playerNode = playerNodes[soundId] {
                        playerNode.volume = newVolume
                    }
                }

                try? await Task.sleep(nanoseconds: UInt64(stepDuration * 1_000_000_000))
            }

            // Stop progressive mode
            stopProgressiveNoise()
        }
    }

    // MARK: - Private Methods

    private func setupAudioForSound(_ activeSound: ActiveSound, initialVolume: Float? = nil) {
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

        // Set volume (use initialVolume if provided, otherwise use activeSound.volume)
        let volume = initialVolume ?? activeSound.volume
        playerNode.volume = volume * playbackState.masterVolume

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
