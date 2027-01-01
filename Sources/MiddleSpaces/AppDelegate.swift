import AppKit
import MiddleSpacesCore

/// Creates the pieces of the app and connects them.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let preferences = Preferences()
    private lazy var indicator = GestureIndicator(preferences: preferences)
    private lazy var recognizer = GestureRecognizer(
        desktop: DesktopReader(), shortcuts: KeyboardShortcutSender(), feedback: indicator
    )
    private lazy var eventTap = MiddleButtonEventTap(
        handler: MiddleButtonHandler(recognizer: recognizer, preferences: preferences)
    )
    private let loginItem = LoginItem()
    private lazy var statusMenu = StatusMenu(preferences: preferences, loginItem: loginItem)
    private lazy var controlKey = ControlKeyMonitor { [weak self] isPressed in
        self?.statusMenu.isControlPressed = isPressed
    }
    private var permissionTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusMenu.refresh()
        if AccessibilityPermission.request() {
            startListening()
        } else {
            waitForPermission()
        }
    }

    private func waitForPermission() {
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] timer in
            guard AccessibilityPermission.isGranted else { return }
            timer.invalidate()
            self?.startListening()
        }
    }

    private func startListening() {
        let isListening = eventTap.start()
        if isListening {
            controlKey.start()
            applyLoginDefault()
        }
        statusMenu.isListening = isListening
    }

    /// If it fails, it tries again the next time the app opens.
    private func applyLoginDefault() {
        guard !preferences.didApplyLoginDefault, loginItem.isAvailable else { return }
        do {
            try loginItem.enable()
            preferences.didApplyLoginDefault = true
        } catch {
            NSLog("Could not open at login: \(error.localizedDescription)")
        }
    }
}
