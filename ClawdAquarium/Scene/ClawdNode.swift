import SpriteKit

/// A single Clawd crab sprite with state machine
final class ClawdNode: SKNode {
    enum State {
        case idle
        case waiting
        case impatient
        case sad
        case celebrating
    }

    private(set) var state: State = .idle
    private let variant: ClawdVariant
    private let bodyNode: SKShapeNode
    private let leftEye: SKShapeNode
    private let rightEye: SKShapeNode
    private let leftClaw: SKShapeNode
    private let rightClaw: SKShapeNode
    private let leftLeg: SKShapeNode
    private let rightLeg: SKShapeNode
    private var activeBubble: SpeechBubbleNode?
    private var waitTimer: Timer?
    private var impatientTimer: Timer?

    init(variant: ClawdVariant) {
        self.variant = variant

        // Body — rounded rectangle (the pixel crab shell)
        bodyNode = SKShapeNode(rectOf: CGSize(width: 40, height: 30), cornerRadius: 8)
        bodyNode.fillColor = SKColor(
            hue: variant.bodyHue,
            saturation: 0.7,
            brightness: 0.8,
            alpha: 1.0
        )
        bodyNode.strokeColor = SKColor(
            hue: variant.bodyHue,
            saturation: 0.8,
            brightness: 0.5,
            alpha: 1.0
        )
        bodyNode.lineWidth = 2

        // Eyes
        let eyeRadius: CGFloat
        switch variant.eyeStyle {
        case .round: eyeRadius = 4
        case .narrow: eyeRadius = 3
        case .big: eyeRadius = 5.5
        }

        leftEye = SKShapeNode(circleOfRadius: eyeRadius)
        leftEye.fillColor = .white
        leftEye.strokeColor = .black
        leftEye.lineWidth = 1.5
        leftEye.position = CGPoint(x: -8, y: 5)

        rightEye = SKShapeNode(circleOfRadius: eyeRadius)
        rightEye.fillColor = .white
        rightEye.strokeColor = .black
        rightEye.lineWidth = 1.5
        rightEye.position = CGPoint(x: 8, y: 5)

        // Pupils
        let leftPupil = SKShapeNode(circleOfRadius: 2)
        leftPupil.fillColor = .black
        leftPupil.strokeColor = .clear
        leftPupil.name = "pupil"

        let rightPupil = SKShapeNode(circleOfRadius: 2)
        rightPupil.fillColor = .black
        rightPupil.strokeColor = .clear
        rightPupil.name = "pupil"

        leftEye.addChild(leftPupil)
        rightEye.addChild(rightPupil)

        // Claws
        leftClaw = SKShapeNode(ellipseOf: CGSize(width: 14, height: 10))
        leftClaw.fillColor = bodyNode.fillColor
        leftClaw.strokeColor = bodyNode.strokeColor
        leftClaw.lineWidth = 2
        leftClaw.position = CGPoint(x: -28, y: 0)

        rightClaw = SKShapeNode(ellipseOf: CGSize(width: 14, height: 10))
        rightClaw.fillColor = bodyNode.fillColor
        rightClaw.strokeColor = bodyNode.strokeColor
        rightClaw.lineWidth = 2
        rightClaw.position = CGPoint(x: 28, y: 0)

        // Legs
        leftLeg = SKShapeNode(rectOf: CGSize(width: 4, height: 8))
        leftLeg.fillColor = bodyNode.fillColor
        leftLeg.strokeColor = .clear
        leftLeg.position = CGPoint(x: -12, y: -18)

        rightLeg = SKShapeNode(rectOf: CGSize(width: 4, height: 8))
        rightLeg.fillColor = bodyNode.fillColor
        rightLeg.strokeColor = .clear
        rightLeg.position = CGPoint(x: 12, y: -18)

        super.init()

        addChild(bodyNode)
        addChild(leftEye)
        addChild(rightEye)
        addChild(leftClaw)
        addChild(rightClaw)
        addChild(leftLeg)
        addChild(rightLeg)

        applyShellPattern()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("Not implemented")
    }

    // MARK: - Shell Pattern

    private func applyShellPattern() {
        switch variant.shellPattern {
        case .solid:
            break
        case .striped:
            for i in stride(from: -12, to: 13, by: 8) {
                let stripe = SKShapeNode(rectOf: CGSize(width: 2, height: 20))
                stripe.fillColor = SKColor(white: 1.0, alpha: 0.15)
                stripe.strokeColor = .clear
                stripe.position = CGPoint(x: CGFloat(i), y: 0)
                bodyNode.addChild(stripe)
            }
        case .dotted:
            for pos in [CGPoint(x: -8, y: -4), CGPoint(x: 8, y: -4), CGPoint(x: 0, y: 4)] {
                let dot = SKShapeNode(circleOfRadius: 3)
                dot.fillColor = SKColor(white: 1.0, alpha: 0.2)
                dot.strokeColor = .clear
                dot.position = pos
                bodyNode.addChild(dot)
            }
        }
    }

    // MARK: - Behaviors

    func startIdling(in bounds: CGSize) {
        state = .idle
        removeAllActions()

        let idleLoop = SKAction.run { [weak self] in
            guard let self, self.state == .idle else { return }
            self.walkToRandom(in: bounds)
        }
        let wait = SKAction.wait(forDuration: 3.0, withRange: 4.0)
        run(SKAction.repeatForever(SKAction.sequence([idleLoop, wait])), withKey: "idle")

        // Gentle bob animation
        let bob = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 3, duration: 1.5),
            SKAction.moveBy(x: 0, y: -3, duration: 1.5),
        ])
        run(SKAction.repeatForever(bob), withKey: "bob")

        // Claw snapping
        animateClaws()
    }

    private func walkToRandom(in bounds: CGSize) {
        let targetX = CGFloat.random(in: 40...(bounds.width - 40))
        let targetY = CGFloat.random(in: 60...120)
        let distance = hypot(targetX - position.x, targetY - position.y)
        let duration = TimeInterval(distance / 30.0)

        // Flip direction
        let scaleX: CGFloat = targetX > position.x ? 1.0 : -1.0
        xScale = abs(xScale) * scaleX

        let walk = SKAction.move(to: CGPoint(x: targetX, y: targetY), duration: duration)
        walk.timingMode = .easeInEaseOut
        run(walk, withKey: "walk")
    }

    private func animateClaws() {
        let snap = SKAction.sequence([
            SKAction.rotate(byAngle: 0.2, duration: 0.3),
            SKAction.rotate(byAngle: -0.2, duration: 0.3),
        ])
        let wait = SKAction.wait(forDuration: 2.0, withRange: 3.0)
        leftClaw.run(SKAction.repeatForever(SKAction.sequence([snap, wait])))
        rightClaw.run(SKAction.repeatForever(SKAction.sequence([snap.reversed(), wait])))
    }

    // MARK: - Permission States

    func showPermissionBubble(toolName: String, requestId: UUID) {
        guard activeBubble == nil else { return }

        state = .waiting
        removeAction(forKey: "idle")
        removeAction(forKey: "walk")

        // Swim to surface area
        let surfaceY = (scene?.size.height ?? 300) - 80
        let moveUp = SKAction.moveTo(y: surfaceY, duration: 0.5)
        moveUp.timingMode = .easeOut
        run(moveUp)

        // Add speech bubble
        let bubble = SpeechBubbleNode(toolName: toolName, requestId: requestId)
        bubble.position = CGPoint(x: 0, y: 35)
        bubble.zPosition = 20
        addChild(bubble)
        activeBubble = bubble

        // Start impatience timer
        startImpatientTimer()
    }

    func dismissBubble(for requestId: UUID) {
        activeBubble?.removeFromParent()
        activeBubble = nil
        waitTimer?.invalidate()
        waitTimer = nil
        impatientTimer?.invalidate()
        impatientTimer = nil
    }

    func celebrate() {
        state = .celebrating

        // Happy jump
        let jump = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 20, duration: 0.15),
            SKAction.moveBy(x: 0, y: -20, duration: 0.15),
            SKAction.moveBy(x: 0, y: 12, duration: 0.12),
            SKAction.moveBy(x: 0, y: -12, duration: 0.12),
        ])

        // Spin claws
        let spinL = SKAction.rotate(byAngle: .pi * 2, duration: 0.4)
        let spinR = SKAction.rotate(byAngle: -.pi * 2, duration: 0.4)
        leftClaw.run(spinL)
        rightClaw.run(spinR)

        run(jump) { [weak self] in
            guard let self, let sceneSize = self.scene?.size else { return }
            self.startIdling(in: sceneSize)
        }
    }

    // MARK: - Impatience & Sadness

    private func startImpatientTimer() {
        // After 10 seconds, become impatient
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in
            guard let self, self.state == .waiting else { return }
            self.becomeImpatient()
        }

        // After 30 seconds, become sad
        DispatchQueue.main.asyncAfter(deadline: .now() + 30) { [weak self] in
            guard let self, self.state == .waiting || self.state == .impatient else { return }
            self.becomeSad()
        }
    }

    private func becomeImpatient() {
        state = .impatient

        // Tap claw animation
        let tap = SKAction.sequence([
            SKAction.moveBy(x: 0, y: -3, duration: 0.15),
            SKAction.moveBy(x: 0, y: 3, duration: 0.15),
        ])
        leftClaw.run(SKAction.repeatForever(SKAction.sequence([tap, SKAction.wait(forDuration: 0.5)])), withKey: "tap")

        // Bubble starts shrinking
        activeBubble?.startShrinking()
    }

    private func becomeSad() {
        state = .sad

        leftClaw.removeAction(forKey: "tap")

        // Droop eyes
        let droop = SKAction.moveBy(x: 0, y: -2, duration: 0.5)
        leftEye.run(droop)
        rightEye.run(droop)

        // Sink down
        let sink = SKAction.moveTo(y: 60, duration: 2.0)
        sink.timingMode = .easeInEaseOut
        run(sink)

        // Darken body
        let darken = SKAction.colorize(with: .gray, colorBlendFactor: 0.3, duration: 1.0)
        bodyNode.run(darken)
    }
}
