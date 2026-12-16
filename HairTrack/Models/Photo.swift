import Foundation
import SwiftData

@Model
final class Photo {
    var date: Date               // capture date chosen by the user (M04)
    var region: HeadRegion
    @Attribute(.externalStorage) var imageData: Data   // big files live outside the database
    var profile: Profile?

    // Diary entries that were added together with this photo.
    // If the photo is deleted, the entries stay (diary is independent, M08).
    @Relationship(deleteRule: .nullify, inverse: \DiaryEntry.photo)
    var diaryEntries: [DiaryEntry] = []

    init(date: Date, region: HeadRegion, imageData: Data) {
        self.date = date
        self.region = region
        self.imageData = imageData
    }
}
