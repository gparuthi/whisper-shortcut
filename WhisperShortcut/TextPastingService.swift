import AppKit
import Foundation

/// Service for automatically pasting text at the cursor position
class TextPastingService {
    
    // MARK: - Constants
    private enum Constants {
        static let pasteDelay: TimeInterval = 0.1 // Small delay between copy and paste
    }
    
    private let clipboardManager: ClipboardManager
    
    init(clipboardManager: ClipboardManager) {
        self.clipboardManager = clipboardManager
    }
    
    /// Automatically paste text at the current cursor position
    /// This copies the text to clipboard and then simulates Cmd+V
    func pasteText(_ text: String) {
        NSLog("🔤 AUTO-PASTE: Starting auto-paste for text length: \(text.count)")
        
        // First, copy the text to clipboard (this also formats it)
        clipboardManager.copyToClipboard(text: text)
        
        // Small delay to ensure clipboard is updated
        DispatchQueue.main.asyncAfter(deadline: .now() + Constants.pasteDelay) {
            self.simulatePaste()
        }
    }
    
    /// Simulate Cmd+V to paste from clipboard
    private func simulatePaste() {
        NSLog("🔤 AUTO-PASTE: Simulating Cmd+V paste")
        
        let source = CGEventSource(stateID: .combinedSessionState)
        
        // Create Cmd+V event
        let cmdDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true)  // V key
        let cmdUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false)
        
        // Add Command modifier
        cmdDown?.flags = .maskCommand
        cmdUp?.flags = .maskCommand
        
        // Post the events
        cmdDown?.post(tap: .cghidEventTap)
        cmdUp?.post(tap: .cghidEventTap)
        
        NSLog("🔤 AUTO-PASTE: Paste events sent successfully")
    }
    
    /// Alternative method using AppleScript (fallback option)
    func pasteTextUsingAppleScript(_ text: String) {
        NSLog("🔤 AUTO-PASTE: Using AppleScript method for text length: \(text.count)")
        
        // Escape special characters for AppleScript
        let escapedText = text
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
            .replacingOccurrences(of: "\r", with: "\\r")
            .replacingOccurrences(of: "\t", with: "\\t")
        
        let script = """
        tell application "System Events"
            keystroke "\(escapedText)"
        end tell
        """
        
        let task = Process()
        task.launchPath = "/usr/bin/osascript"
        task.arguments = ["-e", script]
        
        do {
            try task.run()
            task.waitUntilExit()
            
            if task.terminationStatus == 0 {
                NSLog("🔤 AUTO-PASTE: AppleScript paste completed successfully")
            } else {
                NSLog("🔤 AUTO-PASTE: AppleScript paste failed with status: \(task.terminationStatus)")
            }
        } catch {
            NSLog("🔤 AUTO-PASTE: AppleScript execution error: \(error.localizedDescription)")
        }
    }
    
    /// Paste text using the preferred method (CGEvent by default)
    func pasteTextWithMethod(_ text: String, method: PasteMethod = .cgEvent) {
        switch method {
        case .cgEvent:
            pasteText(text)
        case .appleScript:
            pasteTextUsingAppleScript(text)
        }
    }
}

// MARK: - Paste Method Enum
enum PasteMethod: String, CaseIterable {
    case cgEvent = "cgevent"
    case appleScript = "applescript"
    
    var displayName: String {
        switch self {
        case .cgEvent:
            return "System Events (Recommended)"
        case .appleScript:
            return "AppleScript"
        }
    }
    
    var description: String {
        switch self {
        case .cgEvent:
            return "Fast, native keyboard events"
        case .appleScript:
            return "Compatible with more apps"
        }
    }
}


