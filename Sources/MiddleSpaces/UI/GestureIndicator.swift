import AppKit
import MiddleSpacesCore

/// The capsule next to the cursor that says what the drag will do and how close it is.
final class GestureIndicator: GestureFeedback {
    private static let distanceBelowCursor: CGFloat = 72

    private let preferences: Preferences
    private let content = GestureIndicatorView()
    private lazy var panel = makePanel()
    private var anchor = NSPoint.zero
    private var isShown = false

    init(preferences: Preferences) {
        self.preferences = preferences
    }

    func gestureDidBegin() {
        anchor = NSEvent.mouseLocation
    }

    func gestureDidChange(direction: Direction, action: GestureAction, progress: Double) {
        guard preferences.showsIndicator else { return }
        if !isShown { show() }
        content.update(action: action, title: preferences.language.strings.title(for: action))
        content.fill(toward: direction, progress: progress)
    }

    func gestureDidEnd() {
        guard isShown else { return }
        isShown = false
        fade(to: 0, duration: 0.2) { [weak self] in
            // A new gesture may have started during the fade.
            guard let self, !self.isShown else { return }
            self.panel.orderOut(nil)
        }
    }

    private func show() {
        isShown = true
        let size = GestureIndicatorView.size(for: preferences.language)
        content.userInterfaceLayoutDirection = preferences.language.layoutDirection
        let origin = NSPoint(x: anchor.x - size.width / 2, y: anchor.y - Self.distanceBelowCursor)
        panel.setFrame(NSRect(origin: origin, size: size), display: true)
        panel.alphaValue = 0
        panel.orderFrontRegardless()
        fade(to: 1, duration: 0.15)
    }

    private func fade(to alpha: CGFloat, duration: TimeInterval, completion: (() -> Void)? = nil) {
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = duration
            panel.animator().alphaValue = alpha
        }, completionHandler: completion)
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.ignoresMouseEvents = true
        panel.level = .popUpMenu
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        panel.contentView = content
        return panel
    }
}
