import Foundation
import SwiftData

@Model
final class Profile {
    var name: String
    var pinHash: String          // never store the PIN itself
    var role: Role
    var createdAt: Date

    // Deleting a profile deletes everything that belongs to it (M09).
    @Relationship(deleteRule: .cascade, inverse: \Photo.profile)
    var photos: [Photo] = []

    @Relationship(deleteRule: .cascade, inverse: \DiaryEntry.profile)
    var diaryEntries: [DiaryEntry] = []

    @Relationship(deleteRule: .cascade, inverse: \Comparison.profile)
    var comparisons: [Comparison] = []

    // Doctor <-> patients: a profile can point to another profile.
    // Deleting a doctor only removes the link, the patients stay.
    var doctor: Profile?
    @Relationship(deleteRule: .nullify, inverse: \Profile.doctor)
    var patients: [Profile] = []

    init(name: String, pin: String, role: Role) {
        self.name = name
        self.pinHash = hashPIN(pin)
        self.role = role
        self.createdAt = Date()
    }

    func checkPIN(_ pin: String) -> Bool {
        hashPIN(pin) == pinHash
    }
}
