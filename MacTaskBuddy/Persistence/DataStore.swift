import SwiftData

enum DataStore {
    static let container: ModelContainer = {
        let schema = Schema([Project.self, Reminder.self])
        let configuration = ModelConfiguration(schema: schema)
        return try! ModelContainer(for: schema, configurations: [configuration])
    }()
}
