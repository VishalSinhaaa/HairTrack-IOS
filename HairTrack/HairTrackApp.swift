import SwiftUI
import SwiftData
import Observation

@main
struct HairTrackApp: App {
    // Remembers which profile is logged in (nil = nobody).
    @State private var session = Session()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(session)   // every screen can read the session
        }
        // Creates the database file for all four model classes.
        .modelContainer(for: [Profile.self, Photo.self, DiaryEntry.self, Comparison.self])
    }
}
