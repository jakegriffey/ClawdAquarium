import SwiftUI

/// Popover showing permission request details with approve/deny buttons
struct PermissionDetailView: View {
    let request: PermissionRequest
    @ObservedObject var gameState: GameState
    let onApprove: () -> Void
    let onDeny: () -> Void
    let onDismiss: () -> Void

    @State private var elapsedSeconds: TimeInterval = 0
    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 0) {
            // Dimmed background
            Color.black.opacity(0.3)
                .onTapGesture { onDismiss() }

            // Card
            VStack(spacing: 12) {
                // Header
                HStack {
                    Image(systemName: iconName)
                        .font(.system(size: 18))
                        .foregroundColor(iconColor)
                    Text(request.toolName)
                        .font(.system(size: 16, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    Spacer()
                    Text(timerText)
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundColor(timerColor)
                }

                // Summary
                Text(request.summary)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.white.opacity(0.85))
                    .lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.white.opacity(0.1))
                    )

                // Reward preview
                HStack {
                    Text("Reward: \(potentialReward)")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundColor(.yellow)
                    if gameState.streak > 0 {
                        Text("(x\(streakText) streak)")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(.orange)
                    }
                    Spacer()
                }

                // Buttons
                HStack(spacing: 12) {
                    Button(action: onDeny) {
                        HStack(spacing: 4) {
                            Image(systemName: "xmark")
                            Text("Deny")
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.red.opacity(0.7))
                        )
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut("d", modifiers: [])

                    Button(action: onApprove) {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark")
                            Text("Approve")
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.green.opacity(0.7))
                        )
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.return, modifiers: [])
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(nsColor: NSColor(red: 0.12, green: 0.14, blue: 0.2, alpha: 0.95)))
                    .shadow(radius: 10)
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .onReceive(timer) { _ in
            elapsedSeconds = Date().timeIntervalSince(request.receivedAt)
        }
    }

    // MARK: - Computed

    private var iconName: String {
        switch request.toolName {
        case "Bash": return "terminal"
        case "Edit": return "pencil"
        case "Write": return "doc.text"
        case "Read": return "eye"
        case "Grep": return "magnifyingglass"
        case "Glob": return "folder.badge.questionmark"
        case "Agent": return "person.2"
        default: return "gearshape"
        }
    }

    private var iconColor: Color {
        switch request.toolName {
        case "Bash": return .green
        case "Edit", "Write": return .orange
        case "Read", "Grep", "Glob": return .blue
        default: return .purple
        }
    }

    private var timerText: String {
        String(format: "%.1fs", elapsedSeconds)
    }

    private var timerColor: Color {
        if elapsedSeconds < 5 { return .green }
        if elapsedSeconds < 15 { return .yellow }
        return .red
    }

    private var potentialReward: Int {
        RewardCalculator.calculate(
            elapsedSeconds: elapsedSeconds,
            currentStreak: gameState.streak
        ).coins
    }

    private var streakText: String {
        String(format: "%.1f", min(3.0, 1.0 + Double(gameState.streak) * 0.1))
    }
}
