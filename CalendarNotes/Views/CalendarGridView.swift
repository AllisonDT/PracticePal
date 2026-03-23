import Foundation
import SwiftUI

// A SwiftUI view for displaying the grid of dates for the current month in the calendar.
struct CalendarGridView: View {
    @Binding var currentDate: Date // Binding to handle changes to the current month.
    @Binding var selectedDate: Date? // Binding to handle selected date changes.
    var notes: [Note] // Array of Note objects representing notes on specific dates.
    @Binding var recordings: [Recording] // Binding to handle recording data changes.
    @ObservedObject var audioRecorder = AudioRecorder()

    var body: some View {
        VStack(spacing: 2) {
            // Display the names of weekdays at the top of the calendar.
            HStack {
                ForEach(0..<7, id: \.self) { index in
                    Text(Calendar.current.shortWeekdaySymbols[index])
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                }
            }
            // Display the grid of days for the current month in the calendar.
            ForEach(monthDates(), id: \.self) { week in
                HStack(spacing: 0) {
                    ForEach(week, id: \.self) { date in
                        // Button for each day to handle date selection.
                        Button(action: {
                            selectedDate = date // Set the selected date when tapped.
                        }) {
                            Text("\(Calendar.current.component(.day, from: date))")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(2)
                                .foregroundColor(isSameMonth(date) ? (isToday(date) ? .red : .primary) : .secondary)
                                .overlay(
                                    Circle()
                                        .stroke(Color.blue, lineWidth: selectedDate == date ? 2 : 0) // Highlight selected date with a blue circle.
                                )
                        }
                        .background(
                            getNoteIndicator(for: date) // Display a colored dot if notes or recordings are available on the date.
                                //.frame(width: 4, height: 4)
                                .foregroundColor(.blue)
                                .position(x: 50, y: 12)
                                .opacity(selectedDate == date ? 0 : 1) // Hide the dot if the date is selected.
                        )
                    }
                }
            }
        }
        .onAppear {
            audioRecorder.fetchRecording() // Fetch the initial list of recordings when the view appears
        }
    }
    
    // Calculate and return a 2D array of dates representing the grid of days for the current month.
    private func monthDates() -> [[Date]] {
        let calendar = Calendar.current
        let startDate = calendar.date(from: calendar.dateComponents([.year, .month], from: firstDayOfMonth()))!

        var dates: [[Date]] = []
        var week: [Date] = Array(repeating: Date(), count: 7)
        var currentDate = startDate

        let firstWeekday = calendar.component(.weekday, from: startDate)
        let daysInPreviousMonth = calendar.range(of: .day, in: .month, for: calendar.date(byAdding: .month, value: -1, to: currentDate)!)!.count

        _ = daysInPreviousMonth - firstWeekday + 2

        // Fill in days from the previous month
        for i in 0..<firstWeekday - 1 {
            week[i] = calendar.date(byAdding: .day, value: i - firstWeekday + 1, to: currentDate)!
        }

        // Fill in days from the current month
        while calendar.isDate(currentDate, equalTo: startDate, toGranularity: .month) {
            let weekday = calendar.component(.weekday, from: currentDate) - 1
            week[weekday] = currentDate

            if weekday == 6 {
                dates.append(week)
                week = Array(repeating: Date(), count: 7)
            }

            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }

        // Fill in days from the next month
        let lastWeekday = calendar.component(.weekday, from: currentDate) - 1
        if lastWeekday != 0 || dates.count < 6 {
            for i in lastWeekday..<7 {
                week[i] = calendar.date(byAdding: .day, value: i - lastWeekday, to: calendar.date(byAdding: .month, value: 1, to: currentDate)!)!
            }
            dates.append(week)
        }

        if dates.count < 6 {
            var nextMonthDate = calendar.date(byAdding: .month, value: 1, to: currentDate)!
            var nextMonthWeek: [Date] = []
            // Find the first day of the next month
            let nextMonthStartDate = calendar.date(from: calendar.dateComponents([.year, .month], from: nextMonthDate))!
            // Fill in days from the next month that weren't covered in the previous line
            while nextMonthWeek.count < 7 {
                let nextMonthDay = calendar.component(.day, from: nextMonthDate)
                // Check if the day is already displayed in the previous line
                if !week.contains(where: { calendar.component(.day, from: $0) == nextMonthDay }) {
                    nextMonthWeek.append(nextMonthDate)
                }
                nextMonthDate = calendar.date(byAdding: .day, value: 1, to: nextMonthDate)!
                
                // Break if the next month starts or if the week is complete
                if nextMonthDate == nextMonthStartDate || nextMonthWeek.count == 7 {
                    break
                }
            }
            dates.append(nextMonthWeek)
        }
        return dates
    }
    
    // Get the first day of the current month.
    private func firstDayOfMonth() -> Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: currentDate)
        return calendar.date(from: components)!
    }
    
    // Check if a given date belongs to the same month as the current month.
    private func isSameMonth(_ date: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.isDate(date, equalTo: firstDayOfMonth(), toGranularity: .month)
    }
    
    // Check if a given date is today's date.
    private func isToday(_ date: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.isDate(date, inSameDayAs: Date())
    }
    
    private func getNoteIndicator(for date: Date) -> some View {
        let dateString = date.toString(dateFormat: "MM-dd-yyyy")

        let filteredNotes = notes.filter { note in
            note.noteDate.toString(dateFormat: "MM-dd-yyyy") == dateString
        }

        let filteredRecordings = recordings.filter { recording in
            recording.createdAt.toString(dateFormat: "MM-dd-yyyy") == dateString
        }

        return Group {
            if !filteredRecordings.isEmpty && !filteredNotes.isEmpty {
                VStack {
                    Image(systemName: "pencil")
                        .foregroundColor(.blue)
                        .imageScale(.small)
                        .scaleEffect(0.75)
                    Image(systemName: "record.circle")
                        .foregroundColor(.red)
                        .imageScale(.small)
                        .scaleEffect(0.75)
                }
            } else if !filteredRecordings.isEmpty {
                Image(systemName: "record.circle")
                    .foregroundColor(.red)
                    .imageScale(.small)
            } else if !filteredNotes.isEmpty {
                Image(systemName: "pencil")
                    .foregroundColor(.blue)
                    .imageScale(.small)
            } else {
                Color.clear
            }
        }
    }
}
