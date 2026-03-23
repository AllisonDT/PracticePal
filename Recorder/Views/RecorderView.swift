// This SwiftUI view represents the main user interface for audio recording and playback.
import SwiftUI
import AVFoundation

@available(iOS 16.0, *)
struct RecorderView: View {
    @ObservedObject var audioRecorder: AudioRecorder // The observed AudioRecorder instance to manage audio recording

    @State private var isBottomViewHidden = false // State variable to toggle the visibility of the bottom view
    @State private var startTime: Date? // State variable to keep track of the recording start time
    @State private var elapsedTime: TimeInterval = 0.0 // State variable to keep track of the elapsed time during recording

    var body: some View {
        NavigationView {
            VStack {
                // ListView to display the list of recorded audio files
                ListView(audioRecorder: audioRecorder)

                // Show the bottom view when 'isBottomViewHidden' is true (i.e., during recording)
                if isBottomViewHidden {
                    Text("Recording...")
                        .font(.body)
                    Text(elapsedTimeString()) // Display the elapsed time of the recording
                        .font(.body)
                }

                ZStack {
                    // Button to start recording when audioRecorder.recording is false
                    if audioRecorder.recording == false {
                        Button(action: { self.startRecording() }) {
                            Image(systemName: "mic.circle")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 70, height: 70)
                                .clipped()
                                .foregroundColor(.red)
                                .padding(.bottom, 15)
                        }
                    } else { // Button to stop recording when audioRecorder.recording is true
                        Button(action: { self.stopRecording() }) {
                            Image(systemName: "stop.circle")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 70, height: 70)
                                .clipped()
                                .foregroundColor(.red)
                                .padding(.bottom, 15)
                        }
                    }
                }
            }
        }
        .onAppear {
            isBottomViewHidden = false // Initialize 'isBottomViewHidden' to false when the view appears
        }
        .onChange(of: audioRecorder.recording) { newValue in
            withAnimation {
                isBottomViewHidden = newValue // Toggle the visibility of the bottom view based on the recording status

                // Start or stop the timer based on recording status
                if newValue {
                    startTime = Date()
                    startTimer()
                } else {
                    stopTimer()
                }
            }
        }
    }

    // Function to start audio recording
    func startRecording() {
        audioRecorder.startRecording()
    }

    // Function to stop audio recording
    func stopRecording() {
        audioRecorder.stopRecording()
    }

    // Function to start the timer for recording duration
    func startTimer() {
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            if let startTime = startTime {
                elapsedTime = -startTime.timeIntervalSinceNow
            } else {
                timer.invalidate() // Invalidate the timer if 'startTime' is nil (e.g., recording stopped)
            }
        }
    }

    // Function to stop the timer and reset elapsed time
    func stopTimer() {
        startTime = nil // Reset the start time
        elapsedTime = 0.0 // Reset elapsed time to zero
    }

    // Function to format the elapsed time as a string (MM:SS format)
    func elapsedTimeString() -> String {
        let minutes = Int(elapsedTime) / 60
        let seconds = Int(elapsedTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct RecorderView_Previews: PreviewProvider {
    static var previews: some View {
        if #available(iOS 16.0, *) {
            RecorderView(audioRecorder: AudioRecorder()) // Preview the RecorderView with an instance of AudioRecorder
        } else {
            // Fallback on earlier versions
            Text("This feature requires iOS 16.0 or later.")
        }
    }
}
