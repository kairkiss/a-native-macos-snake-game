import Cocoa
import SwiftUI

class GameWindow: NSWindow {
    init(view: AnyView, background: NSColor = .clear) {
        super.init(contentRect: NSRect(x: 0, y: 0, width: gridSize, height: gridSize),
                   styleMask: .borderless,
                   backing: .buffered,
                   defer: false)
        self.isOpaque = background != .clear
        self.backgroundColor = background
        self.level = .screenSaver
        self.ignoresMouseEvents = true
        self.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        self.contentView = NSHostingView(rootView: view)
    }
}

class ControlPanelWindow: NSPanel {
    init(view: AnyView) {
        // Expanded window size to 620x460 for a premium sidebar lobby interface
        super.init(contentRect: NSRect(x: 0, y: 0, width: 620, height: 460),
                   styleMask: [.titled, .fullSizeContentView, .closable],
                   backing: .buffered,
                   defer: false)
        self.isMovableByWindowBackground = true
        self.titleVisibility = .hidden
        self.titlebarAppearsTransparent = true
        self.level = .floating
        self.isFloatingPanel = true
        self.contentView = NSHostingView(rootView: view)
        self.center()
    }
}
