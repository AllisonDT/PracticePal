import SwiftUI

// A view to add a new note to the list of notes
struct AddNoteView: View {
    @Binding var notes: [Note] // Binding to the array of notes
    @State private var title = "" // State variable for the title (not used in the code)
    @State private var text = "" // State variable for the note text
    @Binding var showingAddNote: Bool // Binding to control the visibility of the add note view
    @Environment(\.presentationMode) var presentationMode // Environment variable to control the presentation mode
    @State private var selectedDate = Date() // State variable for the selected date

    var body: some View {
        NavigationView {
            Form {
                Section() {
                    DatePicker("Date", selection: $selectedDate, displayedComponents: [.date]) // DatePicker for selecting the date
                }
                Section() {
                    TextEditor(text: $text) // TextEditor for entering the note text
                        .font(.body)
                        .frame(minHeight: 350)
                }
            }
            .navigationBarTitle("New Note") // Set the navigation bar title
            .navigationBarItems(
                leading: Button(action: {
                    showingAddNote = false // Set the showingAddNote binding to false to hide the add note view
                    presentationMode.wrappedValue.dismiss() // Dismiss the view presentation mode
                }) {
                    Text("Cancel") // Display a "Cancel" button in the navigation bar
                },
                trailing: Button(action: {
                    saveNote() // Call the saveNote function when the "Save" button is tapped
                    showingAddNote = false // Set the showingAddNote binding to false to hide the add note view
                    presentationMode.wrappedValue.dismiss() // Dismiss the view presentation mode
                }) {
                    Text("Save") // Display a "Save" button in the navigation bar
                }
            )
        }
    }

    func saveNote() {
        let note = Note(text: text, noteDate: selectedDate) // Create a new Note object with the entered text and selected date
        notes.append(note) // Append the note to the array of notes
        text = "" // Clear the text state variable
        guard let data = try? JSONEncoder().encode(notes) else { return } // Encode the notes array as JSON data
        UserDefaults.standard.set(data, forKey: "key") // Save the JSON data to UserDefaults with the "key" key
    }
}
