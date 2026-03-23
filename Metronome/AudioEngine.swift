import AVFoundation

class AudioEngineSetup {
    static func resetAudioEngine(audioEngine: AVAudioEngine) {
        audioEngine.stop()
        audioEngine.reset()
        setupAudioSession()
    }
    
    static func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, options: [.defaultToSpeaker]) // Use defaultToSpeaker option
            try session.setActive(true, options: [.notifyOthersOnDeactivation])
            //try AVAudioSession.sharedInstance().setPreferredSampleRate(44100)
            //try AVAudioSession.sharedInstance().setPreferredIOBufferDuration(256)
        } catch {
            print("Error setting up audio session: \(error.localizedDescription)")
        }
    }

    static func setupAudioEngine(audioEngine: AVAudioEngine, oscillator: AVAudioUnitSampler) {
        audioEngine.attach(oscillator)
        audioEngine.connect(oscillator, to: audioEngine.mainMixerNode, format: nil)
        do {
            try audioEngine.start()
        } catch {
            print("Error starting audio engine: \(error.localizedDescription)")
        }
    }
}
