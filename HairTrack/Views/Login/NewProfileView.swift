import SwiftUI
import SwiftData

struct NewProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name = ""
    @State private var role: Role = .patient
    @State private var pin = ""
    @State private var confirmPin = ""
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    TextField("Name", text: $name)
                    Picker("Role", selection: $role) {
                        ForEach(Role.allCases, id: \.self) { r in
                            Text(r.rawValue.capitalized).tag(r)
                        }
                    }
                }

                Section("PIN") {
                    SecureField("PIN (digits)", text: $pin)
                        .keyboardType(.numberPad)
                    SecureField("Confirm PIN", text: $confirmPin)
                        .keyboardType(.numberPad)
                }

                if showError {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("New profile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") { createProfile() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || pin.isEmpty)
                }
            }
        }
    }

    private func createProfile() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            show("Name cannot be empty.")
            return
        }
        guard pin.count >= 4 else {
            show("PIN must be at least 4 digits.")
            return
        }
        guard pin == confirmPin else {
            show("PINs do not match.")
            return
        }
        let profile = Profile(name: trimmed, pin: pin, role: role)
        context.insert(profile)
        dismiss()
    }

    private func show(_ message: String) {
        errorMessage = message
        showError = true
    }
}
