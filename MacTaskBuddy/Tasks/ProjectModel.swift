import Foundation
import SwiftData

@Model
final class Project {
    // Inline default (not just an init default) is required so SwiftData's automatic
    // lightweight migration can backfill this column on rows that predate it.
    var id: UUID = UUID()
    var name: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Reminder.project)
    var reminders: [Reminder] = []

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
    }
}
