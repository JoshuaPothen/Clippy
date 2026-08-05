import Foundation
import SwiftData

@Model
final class Project {
    var name: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Reminder.project)
    var reminders: [Reminder] = []

    init(name: String) {
        self.name = name
        self.createdAt = Date()
    }
}
