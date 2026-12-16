import Foundation
import SwiftData

@Model
final class Comparison {
    var createdAt: Date
    @Attribute var norwoodStage: NorwoodStage   // the user's own rating (M07)
    var firstPhoto: Photo?
    var secondPhoto: Photo?
    var profile: Profile?

    init(norwoodStage: NorwoodStage, firstPhoto: Photo, secondPhoto: Photo) {
        self.createdAt = Date()
        self.norwoodStage = norwoodStage
        self.firstPhoto = firstPhoto
        self.secondPhoto = secondPhoto
    }
}
