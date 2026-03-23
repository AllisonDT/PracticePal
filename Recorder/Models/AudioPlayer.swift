// This class represents an audio player that handles playback of audio files using AVAudioPlayer.
import Foundation
import SwiftUI
import Combine
import AVFoundation

class AudioPlayer: NSObject, ObservableObject, AVAudioPlayerDelegate {
    let objectWillChange = PassthroughSubject<AudioPlayer, Never>() // Publisher for sending updates to observers
    
    var isPlaying = false { // A boolean flag to track whether audio is currently playing or not
        didSet {
            objectWillChange.send(self) // Notify observers about the updated 'isPlaying' property
        }
    }
    
    var audioPlayer: AVAudioPlayer! // The AVAudioPlayer instance used for audio playback
    
    // Function to start audio playback of a specified audio URL
    func startPlayback(audio: URL) {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord)
            try AVAudioSession.sharedInstance().overrideOutputAudioPort(.speaker)
            try AVAudioSession.sharedInstance().setActive(true, options: [.notifyOthersOnDeactivation])
        } catch {
            print("Playing over the device's speakers failed")
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            do {
                self.audioPlayer = try AVAudioPlayer(contentsOf: audio)
                self.audioPlayer.delegate = self
                self.audioPlayer.volume = 1.0
                self.audioPlayer.play()
                self.isPlaying = true
            } catch {
                print("Playback failed.")
            }
        }
    }
    
    // Function to stop audio playback and reset the player and audio session
    func stopPlayback() {
        audioPlayer.stop() // Stop audio playback
        isPlaying = false // Set the 'isPlaying' flag to false

        do {
            try AVAudioSession.sharedInstance().setActive(false)
        } catch {
            print("Failed to deactivate AVAudioSession.")
        }
    }

    
    // AVAudioPlayerDelegate method called when audio playback finishes
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if flag {
            stopPlayback() // Stop audio playback and reset player and audio session
        }
    }
}
