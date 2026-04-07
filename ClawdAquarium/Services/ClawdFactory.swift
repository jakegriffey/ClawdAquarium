import Foundation
import SpriteKit

/// Generates unique Clawd appearances from session IDs
struct ClawdFactory {
    /// Create a deterministic but visually unique variant from a session ID
    static func variant(for sessionId: String) -> ClawdVariant {
        // Use hash of session ID to generate consistent appearance
        let hash = sessionId.djb2Hash

        let hue = CGFloat(abs(hash) % 360) / 360.0
        let eyeIndex = abs(hash / 360) % ClawdVariant.EyeStyle.allCases.count
        let shellIndex = abs(hash / 1080) % ClawdVariant.ShellPattern.allCases.count

        return ClawdVariant(
            bodyHue: hue,
            eyeStyle: ClawdVariant.EyeStyle.allCases[eyeIndex],
            shellPattern: ClawdVariant.ShellPattern.allCases[shellIndex]
        )
    }
}

private extension String {
    /// DJB2 hash — fast, deterministic string hash
    var djb2Hash: Int {
        var hash = 5381
        for char in utf8 {
            hash = ((hash << 5) &+ hash) &+ Int(char)
        }
        return hash
    }
}
