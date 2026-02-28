import Cocoa
import Carbon

// Global C-function handler
private func hotKeyHandler(nextHandler: EventHandlerCallRef?, event: EventRef?, userData: UnsafeMutableRawPointer?) -> OSStatus {
    // Dispatch to main thread to handle UI updates
    DispatchQueue.main.async {
        HotKeyManager.shared.onHotKey?()
    }
    return noErr
}

class HotKeyManager {
    static let shared = HotKeyManager()
    
    var onHotKey: (() -> Void)?
    private var hotKeyRef: EventHotKeyRef?
    private var eventHandlerRef: EventHandlerRef?
    
    private init() {
        setupHotKey()
    }
    
    private func setupHotKey() {
        // Register Event Handler
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        
        InstallEventHandler(
            GetApplicationEventTarget(), // Revert to Application Target
            hotKeyHandler,
            1,
            &eventType,
            nil,
            &eventHandlerRef
        )
        
        // Register Option + Shift + T
        // T key code is 17 (kVK_ANSI_T)
        // Modifiers: cmdKey (256), shiftKey (512), optionKey (2048), controlKey (4096)
        // Note: Carbon modifiers are different from NSEvent modifiers.
        // cmdKey = 1 << 8
        // shiftKey = 1 << 9
        // alphaLock = 1 << 10
        // optionKey = 1 << 11
        // controlKey = 1 << 12
        
        let hotKeyID = EventHotKeyID(signature: OSType(0x4D54444F), id: 1) // Signature: 'MTDO'
        let modifiers = optionKey | shiftKey
        let keyCode = 17 
        
        RegisterEventHotKey(
            UInt32(keyCode),
            UInt32(modifiers),
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
    }
    
    deinit {
        if let ref = hotKeyRef {
            UnregisterEventHotKey(ref)
        }
        if let handler = eventHandlerRef {
            RemoveEventHandler(handler)
        }
    }
}
