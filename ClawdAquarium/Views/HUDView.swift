import SwiftUI

/// Heads-up display showing coins and streak
struct HUDView: View {
    @ObservedObject var gameState: GameState
    let onShopTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Coin display
            HStack(spacing: 4) {
                Circle()
                    .fill(Color.yellow)
                    .frame(width: 14, height: 14)
                    .overlay(
                        Text("$")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(.orange)
                    )
                Text("\(gameState.coins)")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.5))
            )

            // Streak display
            if gameState.streak > 0 {
                HStack(spacing: 3) {
                    Text("x\(streakMultiplierText)")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(.orange)
                    Image(systemName: "flame.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.orange)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.5))
                )
                .transition(.scale.combined(with: .opacity))
            }

            Spacer()

            // Shop button
            Button(action: onShopTap) {
                Image(systemName: "cart.fill")
                    .font(.system(size: 13))
                    .foregroundColor(.white)
                    .padding(6)
                    .background(Circle().fill(Color.black.opacity(0.5)))
            }
            .buttonStyle(.plain)

            // Stats
            HStack(spacing: 6) {
                Label("\(gameState.totalApproved)", systemImage: "checkmark.circle.fill")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.green)
                Label("\(gameState.totalDenied)", systemImage: "xmark.circle.fill")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.red)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.5))
            )
        }
        .animation(.spring(response: 0.3), value: gameState.streak)
    }

    private var streakMultiplierText: String {
        let multiplier = min(3.0, 1.0 + Double(gameState.streak) * 0.1)
        return String(format: "%.1f", multiplier)
    }
}
