import SwiftUI
import SwiftData

struct DiaryEntryFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let profile: Profile

    // Pass an existing entry to edit it, nil to create a new one.
    var existing: DiaryEntry? = nil

    @State private var type: DiaryType = .medication
    @State private var name = ""
    @State private var dose = ""
    @State private var date = Date()
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Type") {
                    Picker("Type", selection: $type) {
                        ForEach(DiaryType.allCases, id: \.self) { t in
                            Text(t.rawValue.capitalized).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Details") {
                    TextField(type == .medication ? "Medication name" : "Treatment name", text: $name)
                    if type == .medication {
                        TextField("Dose (e.g. 1mg)", text: $dose)
                    }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }

                Section("Notes") {
                    TextField("Optional notes", text: $notes, axis: .vertical)
                        .lineLimit(4, reservesSpace: true)
                }
            }
            .navigationTitle(existing == nil ? "New entry" : "Edit entry")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear { populateIfEditing() }
        }
    }

    private func populateIfEditing() {
        guard let e = existing else { return }
        type = e.type
        name = e.name
        dose = e.dose
        date = e.date
        notes = e.notes
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if let e = existing {
            e.type = type
            e.name = trimmed
            e.dose = dose
            e.date = date
            e.notes = notes
        } else {
            let entry = DiaryEntry(type: type, name: trimmed, dose: dose, date: date, notes: notes)
            entry.profile = profile
            context.insert(entry)
        }
        dismiss()
    }
}
