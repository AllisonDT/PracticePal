// This SwiftUI view represents a list of recorded audio files along with their details.
import SwiftUI
import AudioToolbox
import AVFoundation

@available(iOS 16.0, *)
struct ListView: View {
    @ObservedObject var audioRecorder: AudioRecorder // The observed AudioRecorder instance to manage audio recording
    @State private var searchText = "" // State variable to hold the search text for filtering recordings
    @State private var isRenaming = false // State variable to control whether the user is renaming a recording

    var body: some View {
        List {
            ForEach(filteredRecordings, id: \.createdAt) { recording in
                // Display each recording in a custom RecordingRow view
                RecordingRow(audioURL: recording.fileURL, recording: recording, newName: recording.fileURL.deletingPathExtension().lastPathComponent, isRenaming: isRenaming, audioRecorder: audioRecorder)
            }
        }
        .navigationTitle("Recordings") // Set the title of the navigation bar
        .bold() // Apply bold font to the navigation bar title
        .navigationBarTitleDisplayMode(.inline) // Display the title of the navigation bar in inline mode
        .searchable(text: $searchText) // Enable search functionality with the provided searchText
        .navigationViewStyle(StackNavigationViewStyle()) // Set the navigation view style to stack style
        .onAppear {
            audioRecorder.fetchRecording() // Call fetchRecording() when the ListView appears
        }
    }

    // Computed property to return filtered recordings based on the search text
    var filteredRecordings: [Recording] {
        if searchText.isEmpty {
            return audioRecorder.recordings // Return all recordings when the search text is empty
        } else {
            // Filter the recordings based on whether their lastPathComponent contains the search text (case-insensitive)
            return audioRecorder.recordings.filter { recording in
                recording.fileURL.lastPathComponent.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
}

// Custom SwiftUI view representing a row in the list of recorded audio files
@available(iOS 16.0, *)
struct RecordingRow: View {
    var audioURL: URL
    @ObservedObject var audioPlayer = AudioPlayer()
    var recording: Recording
    @State public var newName: String
    @State private var isEditingName = false
    @State public var isRenaming = false
    @ObservedObject var audioRecorder: AudioRecorder // The observed AudioRecorder instance to manage audio recording
    
    var body: some View {
        HStack {
            HStack {
                ShareLink(item: URL(string: recording.fileURL.absoluteString)!) {
                    Image(systemName: "square.and.arrow.up")
                        .imageScale(.large)
                }
                .buttonStyle(PlainButtonStyle())
                
                VStack(alignment: .leading) {
                    Text(dateFormatterRecordings.string(from: recording.createdAt))
                        .font(.headline)
                        .foregroundColor(.accentColor)
                    
                    if isEditingName {
                        TextField("Enter new name", text: $newName) { isEditing in
                            self.isEditingName = isEditing
                        } onCommit: {
                            renameRecording()
                        }
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    } else {
                        Button(action: {
                            isEditingName = true
                            newName = recording.fileURL.deletingPathExtension().lastPathComponent
                        }) {
                            Text(recording.fileURL.deletingPathExtension().lastPathComponent)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .lineLimit(1)
                                .truncationMode(.tail)
                        }
                    }
                }
            }
            if audioPlayer.isPlaying == false {
                Button(action: {
                    self.audioPlayer.startPlayback(audio: recording.fileURL)
                }) {
                    Image(systemName: "play.fill")
                        .imageScale(.large)
                }
                .buttonStyle(PlainButtonStyle())
            } else {
                Button(action: {
                    self.audioPlayer.stopPlayback()
                }) {
                    Image(systemName: "stop.fill")
                        .imageScale(.large)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .background(Color.clear)
        .cornerRadius(5)
        .swipeActions (edge: .trailing, allowsFullSwipe: false) {
            Button(action: {
                deleteRecording()
            }) {
                Label("Delete", systemImage: "trash")
            }
            .tint(.red)
        }
    }

    func deleteRecording() {
        audioRecorder.fetchRecording()
        audioRecorder.deleteRecording(urlsToDelete: [recording.fileURL])
        audioRecorder.fetchRecording() // Call the fetchRecording function to update the recording list
    }

    func renameRecording() {
        audioRecorder.renameRecording(recording: recording, newName: newName)
    }


}


// DateFormatter to display the recording's creation date in a formatted string
let dateFormatterRecordings: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "MMM d, yyyy"
    return formatter
}()


struct ListView_Previews: PreviewProvider {
    static var previews: some View {
        if #available(iOS 16.0, *) {
            ListView(audioRecorder: AudioRecorder())
        } else {
            // Fallback on earlier versions
            Text("This feature requires iOS 16.0 or later.")
        }
    }
}
