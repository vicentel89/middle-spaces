import CoreGraphics
import Foundation

public protocol DesktopReading {
    /// `nil` if macOS did not answer.
    func readOverlay() -> Overlay?
    func readSpaces(at point: CGPoint) -> SpaceLayout?
}

public protocol ShortcutSending {
    func send(_ shortcut: SystemShortcut)
}

public protocol GestureFeedback: AnyObject {
    func gestureDidBegin()
    /// - Parameter progress: from 0 to 1, where 1 triggers the action.
    func gestureDidChange(direction: Direction, action: GestureAction, progress: Double)
    func gestureDidEnd()
}

/// Turns the movement of a drag into Mission Control actions.
public final class GestureRecognizer {
    enum Tuning {
        /// Distance, in pixels, that triggers an action.
        static let triggerDistance = 60.0
        /// Shorter movements may still be a click, so they show nothing.
        static let feedbackDistance = 4.0
        /// How long movement is ignored while macOS animates.
        static let animationPause = 0.4
        static let overlayRefreshInterval = 0.1
        /// Time macOS needs to report the overlay that an action opened or closed.
        static let overlaySettlingTime = 0.4
    }

    private let desktop: DesktopReading
    private let shortcuts: ShortcutSending
    private weak var feedback: GestureFeedback?
    private let now: () -> TimeInterval

    private var state = DesktopState()
    private var offset = CGVector.zero
    private var direction = Direction.right
    private var hasTriggered = false
    private var ignoresMovementUntil: TimeInterval = 0
    private var nextOverlayRefresh: TimeInterval = 0

    public init(
        desktop: DesktopReading,
        shortcuts: ShortcutSending,
        feedback: GestureFeedback,
        now: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    ) {
        self.desktop = desktop
        self.shortcuts = shortcuts
        self.feedback = feedback
        self.now = now
    }

    public func begin(at point: CGPoint) {
        offset = .zero
        hasTriggered = false
        state = DesktopState(overlay: desktop.readOverlay() ?? .nothing, spaces: desktop.readSpaces(at: point))
        nextOverlayRefresh = now() + Tuning.overlayRefreshInterval
        feedback?.gestureDidBegin()
    }

    public func move(by delta: CGVector) {
        let time = now()
        refreshOverlayIfNeeded(at: time)
        accumulate(delta, at: time)
        if distance >= Tuning.triggerDistance { trigger(at: time) }
        if hasTriggered || distance > Tuning.feedbackDistance { reportProgress() }
    }

    /// - Returns: `false` if the drag was too short to be a gesture, so it was really a click.
    public func end() -> Bool {
        feedback?.gestureDidEnd()
        return hasTriggered
    }

    private var distance: Double { max(abs(offset.dx), abs(offset.dy)) }

    private func refreshOverlayIfNeeded(at time: TimeInterval) {
        guard time >= nextOverlayRefresh else { return }
        if let overlay = desktop.readOverlay() { state.overlay = overlay }
        nextOverlayRefresh = time + Tuning.overlayRefreshInterval
    }

    private func accumulate(_ delta: CGVector, at time: TimeInterval) {
        guard time >= ignoresMovementUntil else { return }
        offset.dx += delta.dx
        offset.dy += delta.dy
        direction = Direction(x: offset.dx, y: offset.dy) ?? direction
    }

    private func trigger(at time: TimeInterval) {
        hasTriggered = true
        offset = .zero
        let action = GestureAction(direction: direction, state: state)
        guard let shortcut = action.shortcut else { return }
        shortcuts.send(shortcut)
        state.apply(action)
        nextOverlayRefresh = time + Tuning.overlaySettlingTime
        if action.needsPauseAfterwards { ignoresMovementUntil = time + Tuning.animationPause }
    }

    private func reportProgress() {
        let action = GestureAction(direction: direction, state: state)
        let progress = action.isAvailable ? min(1, distance / Tuning.triggerDistance) : 0
        feedback?.gestureDidChange(direction: direction, action: action, progress: progress)
    }
}
