import Foundation

/// Incoming permission request from Claude Code via the hook system
struct PermissionRequest: Codable, Identifiable {
    let id: UUID
    let sessionId: String
    let toolName: String
    let toolInput: [String: AnyCodableValue]
    let permissionMode: String?
    let receivedAt: Date

    enum CodingKeys: String, CodingKey {
        case sessionId = "session_id"
        case toolName = "tool_name"
        case toolInput = "tool_input"
        case permissionMode = "permission_mode"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = UUID()
        self.sessionId = try container.decode(String.self, forKey: .sessionId)
        self.toolName = try container.decode(String.self, forKey: .toolName)
        self.toolInput = try container.decode([String: AnyCodableValue].self, forKey: .toolInput)
        self.permissionMode = try container.decodeIfPresent(String.self, forKey: .permissionMode)
        self.receivedAt = Date()
    }

    init(sessionId: String, toolName: String, toolInput: [String: AnyCodableValue]) {
        self.id = UUID()
        self.sessionId = sessionId
        self.toolName = toolName
        self.toolInput = toolInput
        self.permissionMode = nil
        self.receivedAt = Date()
    }

    /// Human-readable summary of what the tool wants to do
    var summary: String {
        switch toolName {
        case "Bash":
            return toolInput["command"]?.stringValue ?? "Run command"
        case "Edit", "Write", "Read":
            return toolInput["file_path"]?.stringValue ?? "\(toolName) file"
        case "Grep":
            return "Search: \(toolInput["pattern"]?.stringValue ?? "...")"
        case "Glob":
            return "Find: \(toolInput["pattern"]?.stringValue ?? "...")"
        default:
            return toolName
        }
    }

    /// Short label for the speech bubble
    var shortLabel: String {
        if toolName.hasPrefix("mcp__") {
            let parts = toolName.split(separator: "__")
            return parts.count >= 3 ? String(parts[2]) : toolName
        }
        return toolName
    }
}

/// Type-erased JSON value for tool_input
enum AnyCodableValue: Codable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case object([String: AnyCodableValue])
    case array([AnyCodableValue])
    case null

    var stringValue: String? {
        if case .string(let s) = self { return s }
        return nil
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let s = try? container.decode(String.self) { self = .string(s) }
        else if let i = try? container.decode(Int.self) { self = .int(i) }
        else if let d = try? container.decode(Double.self) { self = .double(d) }
        else if let b = try? container.decode(Bool.self) { self = .bool(b) }
        else if let o = try? container.decode([String: AnyCodableValue].self) { self = .object(o) }
        else if let a = try? container.decode([AnyCodableValue].self) { self = .array(a) }
        else if container.decodeNil() { self = .null }
        else { throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unsupported JSON value") }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let s): try container.encode(s)
        case .int(let i): try container.encode(i)
        case .double(let d): try container.encode(d)
        case .bool(let b): try container.encode(b)
        case .object(let o): try container.encode(o)
        case .array(let a): try container.encode(a)
        case .null: try container.encodeNil()
        }
    }
}
