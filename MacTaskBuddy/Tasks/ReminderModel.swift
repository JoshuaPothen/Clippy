import Foundation
import SwiftData

@Model
final class Reminder {
    var id: UUID
    var text: String
    var isCompleted: Bool
    var dueDate: Date?
    /// Set once ReminderDueWatcher has fired for this reminder, so it isn't nagged repeatedly.
    var notifiedAt: Date?
    var project: Project?

    init(text: String, dueDate: Date? = nil, project: Project? = nil) {
        self.id = UUID()
        self.text = text
        self.isCompleted = false
        self.dueDate = dueDate
        self.notifiedAt = nil
        self.project = project
    }
}
