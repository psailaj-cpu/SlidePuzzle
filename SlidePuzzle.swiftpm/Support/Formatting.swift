import Foundation

extension Int {
    /// Formats a count of seconds as a `m:ss` clock string, e.g. `75 -> "1:15"`.
    var asClock: String {
        let minutes = self / 60
        let seconds = self % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
