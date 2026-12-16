import SwiftUI

struct DoctorHomeView: View {
    @Environment(Session.self) private var session
    let profile: Profile
    @State private var showAssign = false

    var body: some View {
        NavigationStack {
            List {
                if profile.patients.isEmpty {
                    Text("No patients assigned yet.")
                }
                ForEach(profile.patients) { patient in
                    NavigationLink(patient.name) {
                        PatientGateView(patient: patient)
                    }
                }
            }
            .navigationTitle("My patients")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Assign patient") { showAssign = true }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Log out") { session.currentProfile = nil }
                }
            }
            .sheet(isPresented: $showAssign) { AssignPatientView(doctor: profile) }
        }
    }
}
