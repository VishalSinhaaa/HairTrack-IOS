import SwiftUI
import SwiftData

/// Decides which "world" to show:
///   nobody logged in -> ProfileSelectionView
///   patient          -> PatientTabView
///   doctor           -> DoctorHomeView
struct RootView: View {
    @Environment(Session.self) private var session
    @Environment(\.modelContext) private var context

    var body: some View {
        Group {
            if let profile = session.currentProfile {
                switch profile.role {
                case .patient:
                    PatientTabView(profile: profile)
                case .doctor:
                    DoctorHomeView(profile: profile)
                }
            } else {
                ProfileSelectionView()
            }
        }
        .task {
            #if DEBUG
            SampleData.seedIfNeeded(context)
            #endif
        }
    }
}
