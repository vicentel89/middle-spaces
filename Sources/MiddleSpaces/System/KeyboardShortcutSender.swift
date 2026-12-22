import CoreGraphics
import MiddleSpacesCore

/// Presses the Mission Control shortcuts on the user's behalf.
struct KeyboardShortcutSender: ShortcutSending {
    func send(_ shortcut: SystemShortcut) {
        let source = CGEventSource(stateID: .hidSystemState)
        for isKeyDown in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: shortcut.keyCode, keyDown: isKeyDown)
            // A real arrow key also carries the Fn and numeric pad flags.
            event?.flags = [.maskControl, .maskSecondaryFn, .maskNumericPad]
            event?.postAsSynthetic()
        }
    }
}

private extension SystemShortcut {
    var keyCode: CGKeyCode {
        switch self {
        case .controlLeft: return 123
        case .controlRight: return 124
        case .controlDown: return 125
        case .controlUp: return 126
        }
    }
}
