import SwiftUI
import SpriteKit

@main
struct ClawdAquariumApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Empty scene — the floating window is managed by AppDelegate
        Settings {
            EmptyView()
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var floatingWindow: FloatingWindow?
    private let permissionServer = PermissionServer()
    private let gameState = GameState()
    private var agentRegistry: [String: Agent] = [:]

    func applicationDidFinishLaunching(_ notification: Notification) {
        permissionServer.start()

        let aquariumScene = AquariumScene(
            size: CGSize(width: 480, height: 360),
            permissionServer: permissionServer,
            gameState: gameState
        )

        let contentView = AquariumContainerView(
            scene: aquariumScene,
            permissionServer: permissionServer,
            gameState: gameState
        )

        floatingWindow = FloatingWindow(
            contentView: contentView,
            size: CGSize(width: 480, height: 360)
        )
        floatingWindow?.makeKeyAndOrderFront(nil)
    }

    func applicationWillTerminate(_ notification: Notification) {
        permissionServer.stop()
    }
}
