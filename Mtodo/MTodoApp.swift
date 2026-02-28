import SwiftUI
import AppKit

@main
struct MTodoApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

// MARK: - Custom Menu Bar Window
class MenuBarWindow: NSPanel {
    init(contentViewController: NSViewController) {
        // Use .borderless for a clean look, but ensure it can be key
        super.init(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel], // nonactivatingPanel prevents it from stealing focus from other apps, but we handle activation manually
            backing: .buffered,
            defer: false
        )
        
        self.contentViewController = contentViewController
        self.backgroundColor = .clear
        self.isOpaque = false
        self.hasShadow = true
        self.level = .floating
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        self.isMovableByWindowBackground = false
        self.isRestorable = false
        
        // Essential for interaction
        self.hidesOnDeactivate = true
    }
    
    override var canBecomeKey: Bool {
        return true
    }
    
    override var canBecomeMain: Bool {
        return true
    }
}

// MARK: - App Delegate
class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var window: MenuBarWindow?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 1. Setup Content View
        // Pass a closure to handle window resizing from within SwiftUI
        let contentView = ContentView(
            onResize: { [weak self] height in
                self?.resizeWindow(height: height)
            },
            onClose: { [weak self] in
                self?.closeWindow()
            }
        )
        
        // 2. Create Hosting Controller
        let hostingController = NSHostingController(rootView: contentView)
        hostingController.view.layer?.backgroundColor = NSColor.clear.cgColor
        
        // 3. Create Window
        window = MenuBarWindow(contentViewController: hostingController)
        
        // 4. Setup Status Bar Item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "checklist", accessibilityDescription: "MTodo")
            button.action = #selector(statusBarClicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        
        // 5. Setup HotKey
        HotKeyManager.shared.onHotKey = { [weak self] in
            self?.toggleWindow()
        }
        
        // 6. Global Monitor (to close window when clicking outside)
        NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            if let window = self?.window, window.isVisible {
                self?.closeWindow()
            }
        }
    }
    
    // MARK: - Window Management
    
    func resizeWindow(height: CGFloat) {
        guard let window = window else { return }
        let screenHeight = NSScreen.main?.visibleFrame.height ?? 800
        let maxHeight = screenHeight * 0.6
        let newHeight = min(height, maxHeight)
        
        if abs(window.frame.height - newHeight) > 1 {
            var frame = window.frame
            let oldHeight = frame.height
            frame.size.height = newHeight
            // Anchor to top-left (y grows downwards in screen coords)
            frame.origin.y += (oldHeight - newHeight)
            window.setFrame(frame, display: true)
        }
    }
    
    @objc func statusBarClicked(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent!
        
        if event.type == .rightMouseUp {
            let menu = NSMenu()
            menu.addItem(withTitle: "Quit MTodo", action: #selector(quitApp), keyEquivalent: "q")
            menu.popUp(positioning: nil, at: NSPoint(x: 0, y: sender.bounds.height + 5), in: sender)
        } else {
            toggleWindow()
        }
    }
    
    @objc func quitApp() {
        NSApp.terminate(nil)
    }
    
    func toggleWindow() {
        guard let window = window else { return }
        
        if window.isVisible {
            closeWindow()
        } else {
            openWindow()
        }
    }
    
    func openWindow() {
        guard let window = window else { return }
        
        // Position Window (Top Left)
        if let screen = NSScreen.main {
            let visibleFrame = screen.visibleFrame
            let x = visibleFrame.minX + 20
            let y = visibleFrame.maxY - window.frame.height - 20
            window.setFrameOrigin(NSPoint(x: x, y: y))
        }
        
        // Activate App and Show Window
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }
    
    func closeWindow() {
        window?.orderOut(nil)
    }
}
