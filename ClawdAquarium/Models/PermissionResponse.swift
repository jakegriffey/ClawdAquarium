import Foundation

/// Response sent back to Claude Code via the hook system
struct PermissionResponse: Codable {
    let hookSpecificOutput: HookSpecificOutput

    struct HookSpecificOutput: Codable {
        let hookEventName: String
        let decision: Decision

        struct Decision: Codable {
            let behavior: String
            let message: String?
        }
    }

    static func allow() -> PermissionResponse {
        PermissionResponse(
            hookSpecificOutput: HookSpecificOutput(
                hookEventName: "PermissionRequest",
                decision: HookSpecificOutput.Decision(behavior: "allow", message: nil)
            )
        )
    }

    static func deny(message: String = "Denied by Clawd Aquarium") -> PermissionResponse {
        PermissionResponse(
            hookSpecificOutput: HookSpecificOutput(
                hookEventName: "PermissionRequest",
                decision: HookSpecificOutput.Decision(behavior: "deny", message: message)
            )
        )
    }
}
