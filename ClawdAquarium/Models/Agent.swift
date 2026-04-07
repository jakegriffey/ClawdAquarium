import Foundation
import SpriteKit

/// Represents a Claude Code agent session with its associated Clawd
struct Agent: Identifiable, Equatable {
    let id: String // session_id from Claude Code
    let clawdVariant: ClawdVariant
    var lastSeen: Date

    static func == (lhs: Agent, rhs: Agent) -> Bool {
        lhs.id == rhs.id
    }
}

/// Visual properties that make each Clawd unique
struct ClawdVariant: Equatable {
    let bodyHue: CGFloat        // 0...1 hue rotation
    let eyeStyle: EyeStyle
    let shellPattern: ShellPattern

    enum EyeStyle: Int, CaseIterable {
        case round
        case narrow
        case big
    }

    enum ShellPattern: Int, CaseIterable {
        case solid
        case striped
        case dotted
    }
}
