import SwiftUI

struct PinView: View {
    @Environment(Session.self) private var session
    @Environment(\.dismiss) private var dismiss
    let profile: Profile

    @State private var pin = ""
    @State private var failed = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                VStack(spacing: 8) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.tint)
                    Text(profile.name)
                        .font(.title2.bold())
                    Text(profile.role.rawValue.capitalized)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 12) {
                    SecureField("Enter PIN", text: $pin)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 200)
                        .multilineTextAlignment(.center)

                    if failed {
                        Text("Wrong PIN, try again.")
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }

                Button("Unlock") {
                    if profile.checkPIN(pin) {
                        session.currentProfile = profile
                        dismiss()
                    } else {
                        failed = true
                        pin = ""
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(pin.isEmpty)
            }
            .padding()
            .navigationTitle("PIN")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
