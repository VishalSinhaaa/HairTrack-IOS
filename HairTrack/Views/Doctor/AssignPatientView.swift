import SwiftUI
import SwiftData

struct AssignPatientView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let doctor: Profile

    @Query private var allPatients: [Profile]

    @State private var selected: Set<PersistentIdentifier> = []

    var unassigned: [Profile] {
        allPatients.filter { $0.role == .patient && $0.doctor == nil }
    }

    var body: some View {
        NavigationStack {
            Group {
                if unassigned.isEmpty {
                    ContentUnavailableView(
                        "No unassigned patients",
                        systemImage: "person.slash",
                        description: Text("All patient profiles already have a doctor assigned.")
                    )
                } else {
                    List(unassigned) { patient in
                        let isSelected = selected.contains(patient.persistentModelID)
                        Button {
                            if isSelected {
                                selected.remove(patient.persistentModelID)
                            } else {
                                selected.insert(patient.persistentModelID)
                            }
                        } label: {
                            HStack {
                                Text(patient.name)
                                Spacer()
                                if isSelected {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.tint)
                                }
                            }
                        }
                        .tint(.primary)
                    }
                }
            }
            .navigationTitle("Assign patient")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Assign") { assign() }
                        .disabled(selected.isEmpty)
                }
            }
        }
    }

    private func assign() {
        for patient in unassigned where selected.contains(patient.persistentModelID) {
            patient.doctor = doctor
        }
        dismiss()
    }
}
