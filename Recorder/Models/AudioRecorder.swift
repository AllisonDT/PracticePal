// This code defines a class `AudioRecorder` that handles audio recording, sound level monitoring, and managing recorded audio files.

import Foundation
import SwiftUI
import Combine
import AVFoundation

// AudioRecorder class to handle audio recording and management
class AudioRecorder: NSObject, ObservableObject {
    //@Published var soundLevels: CGFloat = 0 // Published property for observing sound levels
    
    override init() {
        super.init()
        fetchRecording() // Fetch existing recordings upon initialization
    }
    
    let objectWillChange = PassthroughSubject<AudioRecorder, Never>() // Publisher for sending updates to observers
    //var amplitudes: [CGFloat] = [] // An array to store sound amplitudes (decibels converted to CGFloat)
    @Published var recordings = [Recording]() // Published property for storing recorded audio files
    
    var recording = false // A boolean flag to track if audio recording is currently in progress
    
    var audioRecorder: AVAudioRecorder! // The AVAudioRecorder instance to handle audio recording
    var displayLink: CADisplayLink? // CADisplayLink to continuously update sound levels
    
    // Function to start audio recording
    func startRecording() {
        let recordingSession = AVAudioSession.sharedInstance()
        
        do {
            try recordingSession.setCategory(.playAndRecord, options: [.defaultToSpeaker])
            try recordingSession.setActive(true)
        } catch {
            print("Failed to set up recording session")
        }
        
        let documentPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioFilename = documentPath.appendingPathComponent("\(Date().toString(dateFormat: "MM-dd-YY 'at' HH:mm:ss")).m4a")
        
        let settings = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 12000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder.record()
            recording = true // Set recording flag to true
            
            // Start updating sound levels
            //displayLink = CADisplayLink(target: self, selector: #selector(updateSoundLevels))
            displayLink?.add(to: .current, forMode: .common)
        } catch {
            print("Could not start recording")
        }

        // Fetch the updated list of recordings
        fetchRecording()
    }
    
    // Function to pause audio recording
    func pauseRecording() {
        audioRecorder.pause()
        recording = false // Set recording flag to false
    }
    
    // Function to resume audio recording
    func resumeRecording() {
        audioRecorder.record()
        recording = true // Set recording flag to true
    }
    
    // Function to stop audio recording
    func stopRecording() {
        audioRecorder.stop()
        recording = false // Set recording flag to false
        
        // Stop updating sound levels
        displayLink?.invalidate()
        displayLink = nil
        
        fetchRecording() // Fetch the updated list of recordings
    }
    
    // Function to fetch existing recordings from the document directory
    func fetchRecording() {
        recordings.removeAll() // Clear the current list of recordings
        let fileManager = FileManager.default
        let documentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let directoryContents = try! fileManager.contentsOfDirectory(at: documentDirectory, includingPropertiesForKeys: nil)
        for audio in directoryContents {
            let recording = Recording(fileURL: audio) // Create Recording instances from the URLs
            recordings.append(recording) // Add the recording to the list
        }
        
        recordings.sort(by: { $0.createdAt.compare($1.createdAt) == .orderedAscending}) // Sort the recordings by creation date
        
        objectWillChange.send(self) // Notify observers about the updated list of recordings
    }
    
    // Function to delete selected recordings
    func deleteRecording(urlsToDelete: [URL]) {
        for url in urlsToDelete {
            print(url)
            do {
                try FileManager.default.removeItem(at: url)
            } catch {
                print("File could not be deleted!")
            }
        }

        // Remove deleted recordings from the list
        recordings.removeAll { deletedRecording in
            urlsToDelete.contains(deletedRecording.fileURL)
        }

        objectWillChange.send(self) // Notify observers about the updated list of recordings
    }

    func renameRecording(recording: Recording, newName: String) {
        let newURL = recording.fileURL.deletingLastPathComponent()
            .appendingPathComponent(newName)
            .appendingPathExtension("m4a")

        do {
            try FileManager.default.moveItem(at: recording.fileURL, to: newURL)
            recording.fileURL = newURL
        } catch {
            print("Error renaming recording: \(error.localizedDescription)")
        }
        fetchRecording()
    }

}
