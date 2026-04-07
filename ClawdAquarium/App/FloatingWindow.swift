import AppKit
import SwiftUI

/// Always-on-top floating panel that doesn't steal focus from the terminal
final class FloatingWindow: NSPanel {
    init<Content: View>(contentView: Content, size: CGSize) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: size.width, height: size.height),
            styleMask: [.titled, .closable, .resizable, .nonactivatingPanel, .hudWindow],
            backing: .buffered,
            defer: false
        )

        self.level = .floating
        self.isFloatingPanel = true
        self.hidesOnDeactivate = false
        self.isMovableByWindowBackground = true
        self.titlebarAppearsTransparent = true
        self.titleVisibility = .hidden
        self.isOpaque = false
        self.backgroundColor = NSColor.clear
        self.hasShadow = true
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        self.animationBehavior = .utilityWindow

        // Minimum aquarium size
        self.minSize = CGSize(width: 320, height: 240)

        // Position in bottom-right of screen
        if let screen = NSScreen.main {
            let screenFrame = screen.visibleFrame
            let x = screenFrame.maxX - size.width - 20
            let y = screenFrame.minY + 20
            self.setFrameOrigin(CGPoint(x: x, y: y))
        }

        let hostingView = NSHostingView(rootView: contentView)
        hostingView.frame = self.contentView?.bounds ?? .zero
        hostingView.autoresizingMask = [.width, .height]
        self.contentView = hostingView
    }

    // Allow the panel to become key so we can click buttons
    override var canBecomeKey: Bool { true }

    // But don't become main — keep terminal focused
    override var canBecomeMain: Bool { false }
}
