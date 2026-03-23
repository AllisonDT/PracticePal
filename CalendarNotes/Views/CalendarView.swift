import SwiftUI

// A SwiftUI view for displaying a calendar with date selection functionality.
struct CalendarView: View {
    @State private var currentDate = Date()
    @Binding var selectedDate: Date? // Binding to handle selected date changes.
    var notes: [Note] // Array of Note objects representing notes on specific dates.
    @Binding var recordings: [Recording] // Binding to handle recording data changes.
    @ObservedObject var audioRecorder: AudioRecorder

    var body: some View {
        VStack {
            // Horizontal navigation bar with month navigation buttons and current month label.
            HStack {
                // Button to navigate to the previous month when tapped.
                Button(action: {
                    self.currentDate = Calendar.current.date(byAdding: .month, value: -1, to: currentDate)!
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title)
                }
                // Label displaying the current month and year.
                Text(dateFormatter.string(from: currentDate))
                    .font(.title2)
                // Button to navigate to the next month when tapped.
                Button(action: {
                    self.currentDate = Calendar.current.date(byAdding: .month, value: 1, to: currentDate)!
                }) {
                    Image(systemName: "chevron.right")
                        .font(.title)
                }
            }.padding(.bottom, 5)

            // Display the calendar grid for the current month.
            CalendarGridView(currentDate: $currentDate, selectedDate: $selectedDate, notes: notes, recordings: $recordings)
        }
        .padding()
        // Allow navigation between months by swiping left or right on the calendar view.
        .gesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.width < 0 {
                        self.currentDate = Calendar.current.date(byAdding: .month, value: 1, to: currentDate)!
                    } else if value.translation.width > 0 {
                        self.currentDate = Calendar.current.date(byAdding: .month, value: -1, to: currentDate)!
                    }
                }
        )
        .onAppear {
            audioRecorder.fetchRecording() // Fetch the updated list of recordings when the view appears
        }
    }
}

// A DateFormatter instance for formatting month and year strings.
let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "MMMM yyyy"
    return formatter
}()
