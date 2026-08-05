import SwiftUI
import SwiftData

struct DrawerView: View {
    @Binding var isExpanded: Bool
    @Query(sort: \Project.createdAt) private var projects: [Project]
    @Environment(\.modelContext) private var modelContext
    @State private var newProjectName = ""

    var body: some View {
        VStack(spacing: 8) {
            Button {
                isExpanded.toggle()
            } label: {
                HStack {
                    Text("Projects")
                        .font(.caption.bold())
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.up")
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 6) {
                    HStack {
                        TextField("New project", text: $newProjectName)
                            .textFieldStyle(.roundedBorder)
                        Button("Add", action: addProject)
                            .disabled(trimmedProjectName.isEmpty)
                    }

                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(projects) { project in
                                ProjectRow(project: project)
                            }
                        }
                    }
                }
            }
        }
        .font(.caption)
    }

    private var trimmedProjectName: String {
        newProjectName.trimmingCharacters(in: .whitespaces)
    }

    private func addProject() {
        guard !trimmedProjectName.isEmpty else { return }
        modelContext.insert(Project(name: trimmedProjectName))
        newProjectName = ""
    }
}

private struct ProjectRow: View {
    @Bindable var project: Project
    @Environment(\.modelContext) private var modelContext
    @State private var newReminderText = ""
    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(project.reminders) { reminder in
                    ReminderRow(reminder: reminder)
                }
                HStack {
                    TextField("New reminder", text: $newReminderText)
                        .textFieldStyle(.roundedBorder)
                    Button("Add", action: addReminder)
                        .disabled(trimmedReminderText.isEmpty)
                }
            }
            .padding(.leading, 8)
        } label: {
            HStack {
                Text(project.name)
                Spacer()
                Button {
                    modelContext.delete(project)
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var trimmedReminderText: String {
        newReminderText.trimmingCharacters(in: .whitespaces)
    }

    private func addReminder() {
        guard !trimmedReminderText.isEmpty else { return }
        modelContext.insert(Reminder(text: trimmedReminderText, project: project))
        newReminderText = ""
    }
}

private struct ReminderRow: View {
    @Bindable var reminder: Reminder
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        HStack {
            Button {
                reminder.isCompleted.toggle()
            } label: {
                Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
            }
            .buttonStyle(.plain)

            Text(reminder.text)
                .strikethrough(reminder.isCompleted)
                .foregroundStyle(reminder.isCompleted ? .secondary : .primary)

            Spacer()

            Button {
                modelContext.delete(reminder)
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(.plain)
        }
    }
}
