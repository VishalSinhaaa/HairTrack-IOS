import SwiftUI

struct PatientTabView: View {
    let profile: Profile

    var body: some View {
        TabView {
            NavigationStack { PatientHomeView(profile: profile) }
                .tabItem { Label("Home", systemImage: "house") }

            NavigationStack { CompareView(profile: profile) }
                .tabItem { Label("Compare", systemImage: "square.split.2x1") }

            NavigationStack { DiaryView(profile: profile) }
                .tabItem { Label("Diary", systemImage: "book") }

            NavigationStack { SettingsView(profile: profile) }
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
