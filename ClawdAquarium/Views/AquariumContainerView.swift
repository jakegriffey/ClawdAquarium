import SwiftUI
import SpriteKit

/// Main container: SpriteKit aquarium + SwiftUI overlays
struct AquariumContainerView: View {
    let scene: AquariumScene
    @ObservedObject var permissionServer: PermissionServer
    @ObservedObject var gameState: GameState
    @State private var selectedRequest: PermissionRequest?
    @State private var showShop = false

    var body: some View {
        ZStack {
            // SpriteKit aquarium
            SpriteView(scene: scene, options: [.allowsTransparency])
                .ignoresSafeArea()
                .onTapGesture { location in
                    handleTap(at: location)
                }

            // HUD overlay
            VStack {
                HUDView(gameState: gameState, onShopTap: { showShop.toggle() })
                    .padding(.top, 8)
                    .padding(.horizontal, 8)
                Spacer()
            }

            // Permission detail popover
            if let request = selectedRequest {
                PermissionDetailView(
                    request: request,
                    gameState: gameState,
                    onApprove: { handleDecision(request: request, approved: true) },
                    onDeny: { handleDecision(request: request, approved: false) },
                    onDismiss: { selectedRequest = nil }
                )
            }

            // Shop overlay
            if showShop {
                ShopView(gameState: gameState, onDismiss: { showShop = false })
            }
        }
        .frame(minWidth: 320, minHeight: 240)
        .background(Color.clear)
    }

    private func handleTap(at location: CGPoint) {
        // Check if tap hit a speech bubble
        if let requestId = scene.requestAt(point: location),
           let request = permissionServer.pendingRequests.first(where: { $0.id == requestId }) {
            selectedRequest = request
        }
    }

    private func handleDecision(request: PermissionRequest, approved: Bool) {
        let elapsed = Date().timeIntervalSince(request.receivedAt)
        let reward = RewardCalculator.calculate(
            elapsedSeconds: elapsed,
            currentStreak: gameState.streak
        )

        // Update game state
        gameState.earnCoins(reward.coins)

        if reward.isFastResponse {
            gameState.incrementStreak()
        }
        if reward.streakBroken {
            gameState.resetStreak()
        }

        if approved {
            gameState.recordApproval()
        } else {
            gameState.recordDenial()
        }

        // Respond to the hook
        permissionServer.respond(to: request.id, approved: approved)

        // Update scene
        scene.dismissBubble(for: request.id)

        selectedRequest = nil
    }
}
