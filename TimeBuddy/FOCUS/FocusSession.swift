import Foundation
import FirebaseFirestore

struct FocusSession: Identifiable, Codable {
    var id: String
    var userId: String
    var taskName: String
    var category: String
    var startTime: Date
    var endTime: Date?
    var duration: Int // in seconds
    var isActive: Bool
    var createdAt: Date
    
    // Computed property for duration in minutes
    var durationInMinutes: Int {
        duration / 60
    }
    
    // Computed property for formatted duration
    var formattedDuration: String {
        let hours = duration / 3600
        let minutes = (duration % 3600) / 60
        let seconds = duration % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    init(
        id: String = UUID().uuidString,
        userId: String,
        taskName: String,
        category: String,
        startTime: Date = Date(),
        endTime: Date? = nil,
        duration: Int = 0,
        isActive: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.taskName = taskName
        self.category = category
        self.startTime = startTime
        self.endTime = endTime
        self.duration = duration
        self.isActive = isActive
        self.createdAt = createdAt
    }
}

// Daily Focus Summary for graphs
struct DailyFocusSummary: Identifiable {
    let id = UUID()
    let date: Date
    let totalMinutes: Int
    let sessionCount: Int
    
    var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    var formattedHours: String {
        let hours = Double(totalMinutes) / 60.0
        return String(format: "%.1fh", hours)
    }
}

// Category Summary for carousel
struct CategorySummary: Identifiable {
    let id = UUID()
    let category: String
    let totalMinutes: Int
    let sessionCount: Int
    let weeklyData: [DailyFocusSummary]
    
    var icon: String {
        switch category {
        case "Study": return "book.fill"
        case "Work": return "briefcase.fill"
        case "Reading": return "book.pages.fill"
        case "Exercise": return "figure.run"
        case "Project": return "folder.fill"
        default: return "star.fill"
        }
    }
    
    var color: String {
        switch category {
        case "Study": return "667eea"
        case "Work": return "764ba2"
        case "Reading": return "FF6B6B"
        case "Exercise": return "4ECDC4"
        case "Project": return "FFE66D"
        default: return "95E1D3"
        }
    }
}
