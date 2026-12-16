import Foundation
import SwiftData

@Model
final class DiaryEntry {
    var type: DiaryType
    var name: String
    var dose: String
    var date: Date
    var notes: String
    var photo: Photo?            // optional link, entries also exist without photos
    var profile: Profile?

    init(type: DiaryType, name: String, dose: String = "", date: Date = Date(), notes: String = "") {
        self.type = type
        self.name = name
        self.dose = dose
        self.date = date
        self.notes = notes
    }
}
