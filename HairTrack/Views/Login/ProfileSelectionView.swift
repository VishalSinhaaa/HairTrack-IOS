import SwiftUI
import SwiftData

struct ProfileSelectionView: View {
    @Query(sort: \Profile.createdAt) private var profiles: [Profile]
    @State private var selectedProfile: Profile?
    @State private var showNewProfile = false

    var body: some View {
        NavigationStack {
            List {
                if profiles.isEmpty {
                    Text("No profiles yet. Tap \"New profile\".")
                }
                ForEach(profiles) { profile in
                    Button {
                        selectedProfile = profile
                    } label: {
                        VStack(alignment: .leading) {
                            Text(profile.name)
                            Text(profile.role.rawValue.capitalized)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Who is using HairTrack?")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("New profile") { showNewProfile = true }
                }
            }
            .sheet(item: $selectedProfile) { profile in
                PinView(profile: profile)
            }
            .sheet(isPresented: $showNewProfile) {
                NewProfileView()
            }
        }
    }
}
