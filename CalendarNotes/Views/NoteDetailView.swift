import SwiftUI

@available(iOS 16.0, *)
struct NoteDetailView: View {
    @Binding var notes: [Note] // Binding to the array of notes
    @State private var editedNoteText: String // State variable for the edited note text
    @State private var isDatePickerShown = false // State variable to control the visibility of the date picker
    @State private var selectedDate = Date() // State variable for the selected date
    var note: Note // The note object being displayed
    @Environment(\.presentationMode) var presentationMode

    init(notes: Binding<[Note]>, note: Note) {
        self._notes = notes
        self.note = note
        self._editedNoteText = State(initialValue: note.text) // Set the initial value of the editedNoteText state to the note's text
        self._selectedDate = State(initialValue: note.noteDate) // Set the initial value of the selectedDate state to the note's noteDate
    }

    var body: some View {
        VStack {
            /*HStack {
                Button(action: { isDatePickerShown.toggle() }) {
                    DatePicker("", selection: $selectedDate, displayedComponents: .date) // DatePicker for selecting the date
                        .datePickerStyle(DefaultDatePickerStyle())
                        .frame(maxHeight: 30)
                        .font(.headline)
                }
                Spacer()
            }*/

            TextEditor(text: $editedNoteText) // TextEditor for editing the note text
                .padding()
                .cornerRadius(5.0)

            Spacer() // Spacer to push the content to the top
        }
        .navigationBarTitleDisplayMode(.automatic)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { isDatePickerShown.toggle() }) {
                    DatePicker("", selection: $selectedDate, displayedComponents: .date) // DatePicker for selecting the date
                        .datePickerStyle(DefaultDatePickerStyle())
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack {
                    Button(action: {
                        exportNoteAsText(note: note)
                    }) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
        .onDisappear {
            // Call the save function when the view is about to disappear
            Task {
                saveEdit()
                presentationMode.wrappedValue.dismiss()
            }
        }
    }

    func saveEdit() {
        if let index = notes.firstIndex(where: { $0.id == note.id }) { // Find the index of the edited note in the array of notes
            let updatedNote = Note(
                id: note.id, // Keep the same ID
                text: editedNoteText, // Update the note text with the edited text
                noteDate: selectedDate // Update the note date with the selected date
            )
            notes[index] = updatedNote // Replace the note at the found index with the updated note
            save() // Call the save function to update the JSON data in UserDefaults
        }
    }
    
    func save() {
        guard let data = try? JSONEncoder().encode(notes) else { return }
        UserDefaults.standard.set(data, forKey: "key")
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
}
