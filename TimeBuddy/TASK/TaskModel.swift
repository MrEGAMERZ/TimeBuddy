import Foundation
import SwiftData
import SwiftUI

@Model
class Task {
    var id: UUID
    var title: String
    var taskDescription: String
    var dueDate: Date
    var isCompleted: Bool
    var priority: Priority
    var category: Category
    var estimatedMinutes: Int
    var actualMinutes: Int
    var createdAt: Date
    
    init(
        title: String,
        description: String = "",
        dueDate: Date = Date(),
        priority: Priority = .medium,
        category: Category = .other,
        estimatedMinutes: Int = 30
    ) {
        self.id = UUID()
        self.title = title
        self.taskDescription = description
        self.dueDate = dueDate
        self.isCompleted = false
        self.priority = priority
        self.category = category
        self.estimatedMinutes = estimatedMinutes
        self.actualMinutes = 0
        self.createdAt = Date()
    }
}

enum Priority: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"
    
    var color: String {
        switch self {
        case .low: return "green"
        case .medium: return "yellow"
        case .high: return "orange"
        case .urgent: return "red"
        }
    }
    
    // Helper to convert string color to SwiftUI Color
    var swiftUIColor: Color {
        switch self {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .urgent: return .red
        }
    }
}

enum Category: String, Codable, CaseIterable {
    case study = "Study"
    case assignment = "Assignment"
    case exam = "Exam"
    case project = "Project"
    case reading = "Reading"
    case exercise = "Exercise"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .study: return "book.fill"
        case .assignment: return "doc.text.fill"
        case .exam: return "pencil.and.list.clipboard"
        case .project: return "folder.fill"
        case .reading: return "book.pages.fill"
        case .exercise: return "figure.run"
        case .other: return "star.fill"
        }
    }
}


import Foundation

struct FirestoreTask: Identifiable, Codable {
    var id: String
    var title: String
    var description: String
    var dueDate: Date
    var isCompleted: Bool
    var priority: String
    var category: String
    var estimatedMinutes: Int
    var actualMinutes: Int
    var createdAt: Date
}


