import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(Session.self) private var session
    @Environment(\.modelContext) private var context
    let profile: Profile

    @State private var showDeleteDialog = false
    @State private var showChangePIN = false

    var body: some View {
        List {
            Section {
                NavigationLink("Info and legal") { InfoView() }
                Button("Change PIN") { showChangePIN = true }
            }
            Section {
                Button("Log out") { session.currentProfile = nil }
                Button("Delete profile", role: .destructive) { showDeleteDialog = true }
            }
        }
        .navigationTitle("Settings")
        .confirmationDialog("Delete profile?", isPresented: $showDeleteDialog, titleVisibility: .visible) {
            Button("Delete everything", role: .destructive) {
                context.delete(profile)
                session.currentProfile = nil
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This permanently deletes all photos, diary entries and comparisons.")
        }
        .sheet(isPresented: $showChangePIN) {
            ChangePINView(profile: profile)
        }
    }
}

// MARK: - Change PIN sheet

struct ChangePINView: View {
    @Environment(\.dismiss) private var dismiss
    let profile: Profile

    @State private var currentPIN = ""
    @State private var newPIN = ""
    @State private var confirmPIN = ""
    @State private var errorMessage = ""
    @State private var success = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Current PIN") {
                    SecureField("Current PIN", text: $currentPIN)
                        .keyboardType(.numberPad)
                }
                Section("New PIN") {
                    SecureField("New PIN (min 4 digits)", text: $newPIN)
                        .keyboardType(.numberPad)
                    SecureField("Confirm new PIN", text: $confirmPIN)
                        .keyboardType(.numberPad)
                }
                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
                if success {
                    Section {
                        Text("PIN changed successfully.")
                            .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle("Change PIN")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { changePIN() }
                        .disabled(currentPIN.isEmpty || newPIN.isEmpty || confirmPIN.isEmpty)
                }
            }
        }
    }

    private func changePIN() {
        guard profile.checkPIN(currentPIN) else {
            errorMessage = "Current PIN is wrong."
            return
        }
        guard newPIN.count >= 4 else {
            errorMessage = "New PIN must be at least 4 digits."
            return
        }
        guard newPIN == confirmPIN else {
            errorMessage = "New PINs do not match."
            return
        }
        profile.pinHash = hashPIN(newPIN)
        errorMessage = ""
        success = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { dismiss() }
    }
}
