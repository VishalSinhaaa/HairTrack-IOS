import Foundation
import SwiftData

#if DEBUG
/// Creates demo profiles once, so you can test the navigation before
/// "create profile" exists. Delete this file when slice 1 works.
/// Demo PINs: Dr. Weber 0000, Alex 1111, Sam 2222.
enum SampleData {
    @MainActor
    static func seedIfNeeded(_ context: ModelContext) {
        let count = (try? context.fetchCount(FetchDescriptor<Profile>())) ?? 0
        guard count == 0 else { return }

        let doctor = Profile(name: "Dr. Weber", pin: "0000", role: .doctor)
        let alex = Profile(name: "Alex", pin: "1111", role: .patient)
        let sam = Profile(name: "Sam", pin: "2222", role: .patient)
        context.insert(doctor)
        context.insert(alex)
        context.insert(sam)
        alex.doctor = doctor
        sam.doctor = doctor
    }
}
#endif
