import Foundation

// Codable lets SwiftData store them. RawRepresentable (String/Int) is what ends up in the database.

enum Role: String, Codable, CaseIterable {
    case patient
    case doctor
}

enum HeadRegion: String, Codable, CaseIterable {
    case hairline
    case crown
}

enum DiaryType: String, Codable, CaseIterable {
    case medication
    case treatment   // e.g. microneedling
}

enum NorwoodStage: Int, Codable, CaseIterable {
    case stage1 = 1, stage2, stage3, stage4, stage5, stage6, stage7
}
