import SpriteKit

/// Speech bubble that appears above a Clawd when a permission is requested
final class SpeechBubbleNode: SKNode {
    let requestId: UUID
    private let bubbleShape: SKShapeNode
    private let label: SKLabelNode
    private let timerBorder: SKShapeNode

    init(toolName: String, requestId: UUID) {
        self.requestId = requestId

        // Bubble body
        let bubbleSize = CGSize(width: 70, height: 32)
        let bubblePath = CGMutablePath()
        bubblePath.addRoundedRect(
            in: CGRect(x: -bubbleSize.width / 2, y: 0, width: bubbleSize.width, height: bubbleSize.height),
            cornerWidth: 10,
            cornerHeight: 10
        )
        // Tail triangle
        bubblePath.move(to: CGPoint(x: -6, y: 0))
        bubblePath.addLine(to: CGPoint(x: 0, y: -8))
        bubblePath.addLine(to: CGPoint(x: 6, y: 0))

        bubbleShape = SKShapeNode(path: bubblePath)
        bubbleShape.fillColor = .white
        bubbleShape.strokeColor = SKColor(red: 0.2, green: 0.7, blue: 0.3, alpha: 1.0)
        bubbleShape.lineWidth = 2
        bubbleShape.zPosition = 0

        // Timer border (overlays the bubble, changes color over time)
        timerBorder = SKShapeNode(path: bubblePath)
        timerBorder.fillColor = .clear
        timerBorder.strokeColor = SKColor(red: 0.2, green: 0.8, blue: 0.3, alpha: 0.8)
        timerBorder.lineWidth = 3
        timerBorder.zPosition = 1

        // Tool name label
        label = SKLabelNode(text: toolName)
        label.fontName = "Menlo-Bold"
        label.fontSize = 12
        label.fontColor = SKColor(red: 0.15, green: 0.15, blue: 0.2, alpha: 1.0)
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.position = CGPoint(x: 0, y: bubbleSize.height / 2)
        label.zPosition = 2

        super.init()

        addChild(bubbleShape)
        addChild(timerBorder)
        addChild(label)

        // Pop-in animation
        setScale(0)
        let popIn = SKAction.sequence([
            SKAction.scale(to: 1.1, duration: 0.15),
            SKAction.scale(to: 1.0, duration: 0.08),
        ])
        run(popIn)

        // Gentle pulse
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.04, duration: 0.8),
            SKAction.scale(to: 1.0, duration: 0.8),
        ])
        run(SKAction.repeatForever(pulse), withKey: "pulse")
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("Not implemented")
    }

    /// Transition bubble border from green → yellow → red
    func startShrinking() {
        removeAction(forKey: "pulse")

        // Color shift: green → yellow → red over 20 seconds
        let toYellow = SKAction.customAction(withDuration: 10) { [weak self] _, elapsed in
            let t = elapsed / 10.0
            self?.timerBorder.strokeColor = SKColor(
                red: t,
                green: 0.8 - t * 0.3,
                blue: 0.3 * (1 - t),
                alpha: 0.8
            )
        }
        let toRed = SKAction.customAction(withDuration: 10) { [weak self] _, elapsed in
            let t = elapsed / 10.0
            self?.timerBorder.strokeColor = SKColor(
                red: 1.0,
                green: max(0, 0.5 - t * 0.5),
                blue: 0,
                alpha: 0.8
            )
        }
        timerBorder.run(SKAction.sequence([toYellow, toRed]))

        // Bubble slowly shrinks
        let shrink = SKAction.scale(to: 0.75, duration: 20)
        run(shrink, withKey: "shrink")

        // Urgent wobble
        let wobble = SKAction.sequence([
            SKAction.rotate(byAngle: 0.05, duration: 0.1),
            SKAction.rotate(byAngle: -0.1, duration: 0.2),
            SKAction.rotate(byAngle: 0.05, duration: 0.1),
        ])
        run(SKAction.repeatForever(SKAction.sequence([wobble, SKAction.wait(forDuration: 1.0)])), withKey: "wobble")
    }
}
