import Foundation

struct Note: Codable, Hashable, Identifiable {
    var id = UUID() // Unique identifier for each note
    var text: String // The content of the note
    var noteDate = Date() // The date and time when the note was created
    var dateText: String { // Computed property to convert the noteDate to a formatted string
        dateFormatter.dateFormat = "MMMM d yyyy, hh:mm" // Set the date format to "Month day year, hour:minute"
        return dateFormatter.string(from: noteDate) // Convert the noteDate to a string using the specified format
    }
    
    var dateFormatter: DateFormatter { // Create a DateFormatter instance to format the date
        let formatter = DateFormatter()
        formatter.dateStyle = .medium // Set the date style to medium (e.g., "Jan 1, 2023")
        formatter.timeStyle = .none // Set the time style to none (omit the time)
        formatter.locale = Locale.current // Set the locale to the current user's locale
        return formatter // Return the configured DateFormatter instance
    }
}
