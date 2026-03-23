import SwiftUI
import Foundation

struct CalendarNoteView: View {
    // Enum to represent search items, either a note or a recording.
    enum CustomSearchItem: Identifiable {
        // Define cases for each type and provide an ID for each item.
        case note(Note)
        case recording(Recording)

        var id: String {
            switch self {
            case .note(let note):
                return "Note-\(note.id)"
            case .recording(let recording):
                return "Recording-\(recording.createdAt)"
            }
        }
        // Initializers for creating search items for notes and recordings.
        init(note: Note) {
            self = .note(note)
        }
        init(recording: Recording) {
            self = .recording(recording)
        }
        // Computed properties to access the underlying note or recording from the search item.
        var note: Note? {
            if case let .note(note) = self {
                return note
            }
            return nil
        }
        var recording: Recording? {
            if case let .recording(recording) = self {
                return recording
            }
            return nil
        }
    }

    // State variables for managing various aspects of the view.
    @State private var showingAddNote = false
    @State private var search = ""
    @State private var searchByDate = ""
    private var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy"
        return formatter
    }()
    @State var itemToDelete: Note?
    @State private var showSheet = false
    @State private var selectedDate: Date?
    @State private var isCalendarVisible = true
    @State private var storedSelectedDate: Date?
    @ObservedObject var audioRecorder = AudioRecorder()
    @State private var isKeyboardVisible = false
    let fileManager = FileManager.default


    // State variable to store the notes.
    @State var notes: [Note] = {
        guard let data = UserDefaults.standard.data(forKey: "key")
        else { return [] }
        if let json = try? JSONDecoder().decode([Note].self, from: data){
            return json
        }
        return []
    }()
    
    // Computed property to filter the notes based on search and selected date.
    var filteredNotes: [Note] {
        let searchFilteredNotes: [Note]
        if !search.isEmpty {
            searchFilteredNotes = notes.filter { note in
                note.dateText.localizedCaseInsensitiveContains(search) ||
                note.text.localizedCaseInsensitiveContains(search)
            }
        } else {
            searchFilteredNotes = notes
        }

        if let selectedDate = selectedDate, search.isEmpty {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "MMM d, yyyy" // Updated to "MMM d, yyyy" to allow for both single-digit and double-digit days
            let dateString = dateFormatter.string(from: selectedDate)

            return notes.filter { note in
                dateFormatter.string(from: note.noteDate) == dateString
            }
        } else {
            return searchFilteredNotes
        }
    }

    // Computed property to filter the recordings based on search and selected date.
    var filteredRecordings: [Recording] {
        if !search.isEmpty {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "MMM d, yyyy"

            return audioRecorder.recordings.filter { recording in
                let fileMatches = recording.fileURL.lastPathComponent.localizedCaseInsensitiveContains(search)

                // Format the search string to "MMM d, yyyy" before comparison
                let formattedSearch = dateFormatter.string(from: recording.createdAt).localizedCaseInsensitiveContains(search)

                return fileMatches || formattedSearch
            }
        } else if let selectedDate = selectedDate {
            let calendar = Calendar.current
            let filteredRecordings = audioRecorder.recordings.filter { recording in
                calendar.isDate(recording.createdAt, inSameDayAs: selectedDate)
            }
            return filteredRecordings
        } else {
            return audioRecorder.recordings
        }
    }

    // Computed property to combine and return both filtered notes and recordings as search items.
    var combinedFilteredItems: [CustomSearchItem] {
        let filteredNotes = self.filteredNotes.map { CustomSearchItem(note: $0) }
        let filteredRecordings = self.filteredRecordings.map { CustomSearchItem(recording: $0) }
        return filteredNotes + filteredRecordings
    }
    
    var body: some View {
        NavigationView {
            VStack {
                List(combinedFilteredItems, id: \.id) { item in
                    switch item {
                    case .note(let note):
                        NavigationLink(destination: NoteDetailView(notes: $notes, note: note)) {
                            HStack {
                                Button(action: {
                                    exportNoteAsText(note: note)
                                }) {
                                    Image(systemName: "square.and.arrow.up")
                                        .foregroundColor(Color(UIColor.label))
                                        .imageScale(.large)
                                }
                                VStack(alignment: .leading) {
                                    Text(note.dateText)
                                        .font(.headline)
                                        .foregroundColor(.accentColor)
                                    Text(note.text)
                                        .lineLimit(1)
                                }
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    self.itemToDelete = note
                                    deleteNote()
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .overlay(
                            Rectangle()
                                .foregroundColor(Color(UIColor { traitCollection in
                                    if traitCollection.userInterfaceStyle == .dark {
                                        return UIColor.secondarySystemBackground
                                    } else {
                                        return UIColor.systemBackground
                                    }
                                }))
                                .frame(width: 30, height: 30),
                            alignment: .trailing
                        )
                        .overlay(
                            Image(systemName: "square.and.pencil")
                                .imageScale(.large)
                                .foregroundColor(Color(UIColor.label)), // Use system label color for the pencil icon
                            alignment: .trailing
                        )
                    case .recording(let recording):
                        /*NavigationLink(destination: ListView(audioRecorder: audioRecorder)) {
                            RecordingRow(audioURL: recording.fileURL, recording: recording, newName: recording.fileURL.deletingPathExtension().lastPathComponent, isRenaming: false, audioRecorder: audioRecorder)
                        }*/
                        RecordingRow(audioURL: recording.fileURL, recording: recording, newName: recording.fileURL.deletingPathExtension().lastPathComponent, isRenaming: false, audioRecorder: audioRecorder)
                    }
                }

                .searchable(text: $search)
                .navigationTitle("Notes").bold()
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button(action: { showingAddNote.toggle() }) {
                            Image(systemName: "plus")
                        }
                    }
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            withAnimation {
                                isCalendarVisible.toggle()
                            }
                        }) {
                            Image(systemName: isCalendarVisible ? "calendar" : "calendar")
                                .font(.subheadline)
                                .padding(.vertical, 8)
                                .foregroundColor(.accentColor)
                        }
                    }
                }

                // Calendar view to select dates.
                if isCalendarVisible {
                    CalendarView(selectedDate: $selectedDate, notes: notes, recordings: $audioRecorder.recordings, audioRecorder: audioRecorder)
                        .onAppear {
                            selectedDate = storedSelectedDate ?? Date() // Use the stored selected date if available
                        }
                        .onChange(of: selectedDate) { newValue in
                            storedSelectedDate = newValue // Update the stored selected date
                        }
                        .edgesIgnoringSafeArea(.all)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
                withAnimation {
                    isCalendarVisible = false // Hide the calendar when the keyboard appears
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                withAnimation {
                    isCalendarVisible = true // Show the calendar when the keyboard disappears
                }
            }
        }
        // Sheet view to add a new note.
        .sheet(isPresented: $showingAddNote) {
            AddNoteView(notes: $notes, showingAddNote: $showingAddNote)
        }
    }

    // Function to delete a note.
    func deleteNote() {
        guard let itemToDelete = itemToDelete else { return }
        notes = notes.filter { $0 != itemToDelete }
        save()
    }

    // Function to save notes to UserDefaults.
    func save() {
        guard let data = try? JSONEncoder().encode(notes) else { return }
        UserDefaults.standard.set(data, forKey: "key")
    }
}

struct CalendarNoteView_Previews: PreviewProvider {
    static var previews: some View {
        CalendarNoteView()
    }
}

func exportNoteAsText(note: Note) {
    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "M-d-yyyy"

    let formattedDate = dateFormatter.string(from: note.noteDate)
    let textToExport = "\(formattedDate)\n\(note.text)"

    // Create a temporary file URL for exporting the text
    guard let temporaryDirectory = try? FileManager.default.url(for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: true) else {
        return
    }

    let fileURL = temporaryDirectory.appendingPathComponent("\(formattedDate).txt") // Use the formatted date as the file name

    do {
        try textToExport.write(to: fileURL, atomically: true, encoding: .utf8)
        // Present a share sheet to allow exporting the note as text
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            let activityViewController = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
            window.rootViewController?.present(activityViewController, animated: true, completion: nil)
        }
    } catch {
        print("Error exporting note as text: \(error.localizedDescription)")
    }
}


