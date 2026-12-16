import SwiftUI
import SwiftData

struct DiaryView: View {
    let profile: Profile
    @State private var showForm = false
    @State private var entryToEdit: DiaryEntry?

    var sortedEntries: [DiaryEntry] {
        (profile.diaryEntries).sorted { $0.date > $1.date }
    }

    var body: some View {
        Group {
            if sortedEntries.isEmpty {
                ContentUnavailableView(
                    "No diary entries yet",
                    systemImage: "book",
                    description: Text("Tap \"Add entry\" to log a medication or treatment.")
                )
            } else {
                List {
                    ForEach(sortedEntries) { entry in
                        Button {
                            entryToEdit = entry
                        } label: {
                            DiaryRowView(entry: entry)
                        }
                        .tint(.primary)
                    }
                    .onDelete(perform: deleteEntries)
                }
            }
        }
        .navigationTitle("Diary")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add entry") { showForm = true }
            }
        }
        .sheet(isPresented: $showForm) {
            DiaryEntryFormView(profile: profile)
        }
        .sheet(item: $entryToEdit) { entry in
            DiaryEntryFormView(profile: profile, existing: entry)
        }
    }

    @Environment(\.modelContext) private var context

    private func deleteEntries(at offsets: IndexSet) {
        for index in offsets {
            context.delete(sortedEntries[index])
        }
    }
}

private struct DiaryRowView: View {
    let entry: DiaryEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Label(entry.name, systemImage: entry.type == .medication ? "pills" : "wand.and.stars")
                    .font(.body.bold())
                Spacer()
                Text(entry.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !entry.dose.isEmpty {
                Text(entry.dose)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if !entry.notes.isEmpty {
                Text(entry.notes)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 2)
    }
}
