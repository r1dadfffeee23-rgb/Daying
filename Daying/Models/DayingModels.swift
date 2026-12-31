import Foundation
import SwiftData

@Model
final class NoteEntry {
    var title: String
    var body: String
    var createdAt: Date
    var updatedAt: Date

    init(title: String = "", body: String = "", createdAt: Date = .now) {
        self.title = title
        self.body = body
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }
}

@Model
final class HealthEntry {
    var date: Date
    var waterGlasses: Int
    var movementMinutes: Int
    var mood: String

    init(date: Date = .now, waterGlasses: Int = 0, movementMinutes: Int = 0, mood: String = "Нормально") {
        self.date = date
        self.waterGlasses = waterGlasses
        self.movementMinutes = movementMinutes
        self.mood = mood
    }
}

@Model
final class ExpenseEntry {
    var title: String
    var amount: Double
    var category: String
    var date: Date

    init(title: String = "", amount: Double = 0, category: String = "Інше", date: Date = .now) {
        self.title = title
        self.amount = amount
        self.category = category
        self.date = date
    }
}
