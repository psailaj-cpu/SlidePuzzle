import UIKit
import SwiftUI

extension UIColor {
    /// Creates a color from an `#RRGGBB` (or `RRGGBB`) hex string. Falls back to
    /// gray on malformed input rather than trapping.
    convenience init(hex: String) {
        var string = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if string.hasPrefix("#") { string.removeFirst() }
        var value: UInt64 = 0
        guard string.count == 6, Scanner(string: string).scanHexInt64(&value) else {
            self.init(white: 0.5, alpha: 1)
            return
        }
        let r = CGFloat((value & 0xFF0000) >> 16) / 255
        let g = CGFloat((value & 0x00FF00) >> 8) / 255
        let b = CGFloat(value & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b, alpha: 1)
    }
}

extension Color {
    /// SwiftUI convenience mirroring `UIColor(hex:)`.
    init(hex: String) {
        self.init(uiColor: UIColor(hex: hex))
    }
}
