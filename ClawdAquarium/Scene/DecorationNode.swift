import SpriteKit

/// Purchasable decoration placed in the aquarium
final class DecorationNode: SKNode {
    let itemId: String

    init(item: ShopItem) {
        self.itemId = item.id
        super.init()

        // Placeholder shape decorations (will be replaced with sprites later)
        let node: SKShapeNode
        switch item.id {
        case "plant_kelp":
            node = Self.makeKelp()
        case "rock_small":
            node = Self.makeRock(size: CGSize(width: 20, height: 15))
        case "rock_large":
            node = Self.makeRock(size: CGSize(width: 35, height: 25))
        case "coral_pink":
            node = Self.makeCoral()
        case "chest":
            node = Self.makeChest()
        default:
            node = Self.makeRock(size: CGSize(width: 25, height: 20))
        }
        addChild(node)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("Not implemented")
    }

    private static func makeKelp() -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addCurve(to: CGPoint(x: 5, y: 40), control1: CGPoint(x: -8, y: 15), control2: CGPoint(x: 12, y: 30))
        path.addCurve(to: CGPoint(x: -3, y: 65), control1: CGPoint(x: 0, y: 50), control2: CGPoint(x: -8, y: 55))
        let node = SKShapeNode(path: path)
        node.strokeColor = SKColor(red: 0.1, green: 0.6, blue: 0.2, alpha: 1.0)
        node.lineWidth = 4
        node.lineCap = .round

        // Gentle sway animation
        let sway = SKAction.sequence([
            SKAction.rotate(byAngle: 0.08, duration: 2.0),
            SKAction.rotate(byAngle: -0.08, duration: 2.0),
        ])
        node.run(SKAction.repeatForever(sway))
        return node
    }

    private static func makeRock(size: CGSize) -> SKShapeNode {
        let node = SKShapeNode(ellipseOf: size)
        node.fillColor = SKColor(red: 0.5, green: 0.5, blue: 0.45, alpha: 1.0)
        node.strokeColor = SKColor(red: 0.35, green: 0.35, blue: 0.3, alpha: 1.0)
        node.lineWidth = 1.5
        return node
    }

    private static func makeCoral() -> SKShapeNode {
        let path = CGMutablePath()
        // Simple branching coral
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: 0, y: 20))
        path.addLine(to: CGPoint(x: -10, y: 35))
        path.move(to: CGPoint(x: 0, y: 20))
        path.addLine(to: CGPoint(x: 8, y: 32))
        path.move(to: CGPoint(x: 0, y: 12))
        path.addLine(to: CGPoint(x: -7, y: 22))
        let node = SKShapeNode(path: path)
        node.strokeColor = SKColor(red: 0.9, green: 0.4, blue: 0.5, alpha: 1.0)
        node.lineWidth = 3
        node.lineCap = .round
        return node
    }

    private static func makeChest() -> SKShapeNode {
        let node = SKShapeNode(rectOf: CGSize(width: 24, height: 16), cornerRadius: 3)
        node.fillColor = SKColor(red: 0.6, green: 0.4, blue: 0.1, alpha: 1.0)
        node.strokeColor = SKColor(red: 0.4, green: 0.25, blue: 0.05, alpha: 1.0)
        node.lineWidth = 2

        // Gold gleam
        let gleam = SKShapeNode(circleOfRadius: 2)
        gleam.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.2, alpha: 0.8)
        gleam.strokeColor = .clear
        gleam.position = CGPoint(x: 0, y: 2)
        let sparkle = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.3, duration: 1.0),
            SKAction.fadeAlpha(to: 0.8, duration: 1.0),
        ])
        gleam.run(SKAction.repeatForever(sparkle))
        node.addChild(gleam)
        return node
    }
}
