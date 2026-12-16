import SwiftUI

struct InfoView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("HairTrack helps you document changes of your hair. It does not diagnose and does not replace a doctor.")
            Text("All data stays on this device.")
        }
        .padding()
        .navigationTitle("Info")
    }
}
