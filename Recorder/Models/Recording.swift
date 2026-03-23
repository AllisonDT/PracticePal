import Foundation

// A class representing a recorded audio file, conforming to Identifiable and Codable protocols.
class Recording: Identifiable, Codable {
    var id = UUID()
    var createdAt: Date
    var fileURL: URL
    var dateText: String
    
    init(fileURL: URL) {
        self.fileURL = fileURL
        self.createdAt = getFileDate(for: fileURL)
        self.dateText = createdAt.toString(dateFormat: "MM-dd-yyyy")
    }
}

// Extension to the Date class to convert a Date instance to a formatted String representation.
extension Date {
    func toString(dateFormat format: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = format
        return dateFormatter.string(from: self)
    }
}

// Function to get the creation date of a file from its URL.
func getFileDate(for file: URL) -> Date {
    if let attributes = try? FileManager.default.attributesOfItem(atPath: file.path) as [FileAttributeKey: Any],
        let creationDate = attributes[FileAttributeKey.creationDate] as? Date {
        return creationDate
    } else {
        return Date() // If the creation date cannot be retrieved, return the current date and time as a fallback.
    }
}


