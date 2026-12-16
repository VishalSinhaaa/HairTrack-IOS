import Foundation
import Observation

/// Remembers which profile is logged in (nil = nobody).
@Observable
final class Session {
    var currentProfile: Profile?
}
