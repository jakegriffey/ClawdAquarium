import SpriteKit
import Combine

/// Main SpriteKit scene — the aquarium
final class AquariumScene: SKScene {
    private let permissionServer: PermissionServer
    private let gameState: GameState
    private var cancellables = Set<AnyCancellable>()
    private var clawdNodes: [String: ClawdNode] = [:]  // sessionId -> node
    private var defaultClawd: ClawdNode?

    init(size: CGSize, permissionServer: PermissionServer, gameState: GameState) {
        self.permissionServer = permissionServer
        self.gameState = gameState
        super.init(size: size)
        self.scaleMode = .resizeFill
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("Not implemented")
    }

    override func didMove(to view: SKView) {
        setupBackground()
        setupBubbleEmitter()
        setupDefaultClawd()
        observePermissions()
    }

    // MARK: - Setup

    private func setupBackground() {
        // Water gradient background
        let background = SKShapeNode(rectOf: size)
        background.position = CGPoint(x: size.width / 2, y: size.height / 2)
        background.fillColor = SKColor(red: 0.05, green: 0.15, blue: 0.35, alpha: 1.0)
        background.strokeColor = .clear
        background.zPosition = -10
        addChild(background)

        // Sand floor
        let sand = SKShapeNode(rectOf: CGSize(width: size.width * 2, height: 50))
        sand.position = CGPoint(x: size.width / 2, y: 25)
        sand.fillColor = SKColor(red: 0.76, green: 0.70, blue: 0.50, alpha: 1.0)
        sand.strokeColor = .clear
        sand.zPosition = -5
        addChild(sand)

        // Subtle water caustic overlay (animated)
        let causticAction = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.03, duration: 2.0),
            SKAction.fadeAlpha(to: 0.08, duration: 2.0),
        ])
        let caustic = SKShapeNode(rectOf: size)
        caustic.position = CGPoint(x: size.width / 2, y: size.height / 2)
        caustic.fillColor = SKColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 0.05)
        caustic.strokeColor = .clear
        caustic.zPosition = -4
        caustic.run(SKAction.repeatForever(causticAction))
        addChild(caustic)
    }

    private func setupBubbleEmitter() {
        // Ambient bubbles rising from the bottom
        let emitter = SKNode()
        emitter.position = CGPoint(x: size.width / 2, y: 10)
        emitter.zPosition = 5
        addChild(emitter)

        let spawnBubble = SKAction.run { [weak self] in
            guard let self else { return }
            let bubble = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...5))
            bubble.fillColor = SKColor(white: 1.0, alpha: 0.2)
            bubble.strokeColor = SKColor(white: 1.0, alpha: 0.3)
            bubble.position = CGPoint(
                x: CGFloat.random(in: 20...(self.size.width - 20)),
                y: 10
            )
            bubble.zPosition = 5

            let rise = SKAction.moveBy(x: CGFloat.random(in: -20...20), y: self.size.height + 20, duration: Double.random(in: 4...8))
            let fade = SKAction.fadeOut(withDuration: 1.0)
            let remove = SKAction.removeFromParent()

            bubble.run(SKAction.sequence([rise, fade, remove]))
            self.addChild(bubble)
        }

        let wait = SKAction.wait(forDuration: 0.8, withRange: 1.2)
        run(SKAction.repeatForever(SKAction.sequence([spawnBubble, wait])))
    }

    private func setupDefaultClawd() {
        // One Clawd is always present — the "house crab"
        let variant = ClawdVariant(
            bodyHue: 0.05,  // Orange-brown like the original Clawd
            eyeStyle: .round,
            shellPattern: .solid
        )
        let clawd = ClawdNode(variant: variant)
        clawd.position = CGPoint(x: size.width / 2, y: 80)
        clawd.zPosition = 10
        addChild(clawd)
        clawd.startIdling(in: size)
        defaultClawd = clawd
    }

    // MARK: - Permission Handling

    private func observePermissions() {
        permissionServer.$pendingRequests
            .receive(on: DispatchQueue.main)
            .sink { [weak self] requests in
                self?.handlePermissionUpdates(requests)
            }
            .store(in: &cancellables)
    }

    private func handlePermissionUpdates(_ requests: [PermissionRequest]) {
        for request in requests {
            let sessionId = request.sessionId
            let clawd = clawdForSession(sessionId)
            clawd.showPermissionBubble(toolName: request.shortLabel, requestId: request.id)
        }
    }

    private func clawdForSession(_ sessionId: String) -> ClawdNode {
        if let existing = clawdNodes[sessionId] {
            return existing
        }

        // For now, use the default clawd for all requests
        // Phase 2 will create unique clawds per agent
        return defaultClawd!
    }

    // MARK: - Click Handling

    /// Called from the SwiftUI overlay to identify which request was tapped
    func requestAt(point: CGPoint) -> UUID? {
        let scenePoint = convertPoint(fromView: point)
        let nodes = self.nodes(at: scenePoint)
        for node in nodes {
            if let bubble = node as? SpeechBubbleNode ?? node.parent as? SpeechBubbleNode {
                return bubble.requestId
            }
        }
        return nil
    }

    /// Dismiss the speech bubble for a completed request
    func dismissBubble(for requestId: UUID) {
        guard let clawd = defaultClawd else { return }
        clawd.dismissBubble(for: requestId)
        clawd.celebrate()
    }
}
