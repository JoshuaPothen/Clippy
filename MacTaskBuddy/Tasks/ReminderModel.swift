import Foundation
import SwiftData

@Model
final class Reminder {
    var text: String
    var isCompleted: Bool
    var dueDate: Date?
    var project: Project?

    init(text: String, dueDate: Date? = nil, project: Project? = nil) {
        self.text = text
        self.isCompleted = false
        self.dueDate = dueDate
        self.project = project
    }
}
