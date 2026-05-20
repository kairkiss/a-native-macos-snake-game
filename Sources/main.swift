import Cocoa
import SwiftUI

// MARK: - App Delegate

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var engine: GameEngine!
    var controlWindow: ControlPanelWindow!
    var eventMonitor: Any?
    var localMonitor: Any?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        
        engine = GameEngine()
        
        let contentView = MainControlView(engine: engine)
        controlWindow = ControlPanelWindow(view: AnyView(contentView))
        controlWindow.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "waveform.path", accessibilityDescription: "Window Snake")
            button.action = #selector(toggleControlPanel)
        }
        
        setupKeyMonitors()
        
        // Listen for accessibility permission dynamic updates
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(accessibilityPermissionGranted),
            name: NSNotification.Name("AccessibilityPermissionGranted"),
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(accessibilityPermissionRevoked),
            name: NSNotification.Name("AccessibilityPermissionRevoked"),
            object: nil
        )
    }
    
    @objc func accessibilityPermissionGranted() {
        refreshGlobalKeyMonitor()
    }
    
    @objc func accessibilityPermissionRevoked() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
    }
    
    func applicationDidBecomeActive(_ notification: Notification) {
        // Auto-refresh accessibility status when returning from System Settings
        engine.checkAccessibilityPermission()
        setupKeyMonitors()
    }
    
    @objc func toggleControlPanel() {
        if controlWindow.isVisible {
            controlWindow.orderOut(nil)
        } else {
            controlWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            engine.checkAccessibilityPermission()
            setupKeyMonitors()
        }
    }
    
    private func setupKeyMonitors() {
        // Local monitor (captures keys when app control panel is focused) - always register once
        if localMonitor == nil {
            localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                self?.handleKeyEvent(event)
                return event
            }
        }
        
        refreshGlobalKeyMonitor()
    }
    
    func refreshGlobalKeyMonitor() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
        
        guard AXIsProcessTrusted() else { return }
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleKeyEvent(event)
        }
    }
    
    private func handleKeyEvent(_ event: NSEvent) {
        // Global Boss Key: Option + S (S virtual keycode is 1)
        if event.keyCode == 1 && event.modifierFlags.contains(.option) {
            engine.toggleBossKey()
            return
        }
        
        switch event.keyCode {
        case 126: engine.changeDirection(.up)
        case 125: engine.changeDirection(.down)
        case 123: engine.changeDirection(.left)
        case 124: engine.changeDirection(.right)
        case 49: // Spacebar
            if engine.state == .running { engine.pauseGame() }
            else if engine.state == .paused { engine.resumeGame() }
        default: break
        }
    }
}

// MARK: - Main Entry

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
