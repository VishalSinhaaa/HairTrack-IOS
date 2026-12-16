import SwiftUI

// The patient confirms with their own PIN before the doctor sees any photos.
struct PatientGateView: View {
    let patient: Profile
    @State private var pin = ""
    @State private var unlocked = false
    @State private var failed = false

    var body: some View {
        if unlocked {
            PatientReadOnlyView(patient: patient)
        } else {
            VStack(spacing: 32) {
                VStack(spacing: 8) {
                    Image(systemName: "lock.shield")
                        .font(.system(size: 56))
                        .foregroundStyle(.tint)
                    Text("\(patient.name) must enter their PIN")
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 12) {
                    SecureField("Patient PIN", text: $pin)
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

                Button("Confirm") {
                    if patient.checkPIN(pin) {
                        unlocked = true
                    } else {
                        failed = true
                        pin = ""
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(pin.isEmpty)
            }
            .padding()
            .navigationTitle("Patient PIN")
        }
    }
}
