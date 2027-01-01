import CoreGraphics
import MiddleSpacesCore

/// Decides whether each drag is a gesture or belongs to the app under the cursor.
/// Every method returns the event that app should receive, or `nil` to hide it.
final class MiddleButtonHandler {
    private enum Drag {
        case none
        case gesture
        case passedToApp(hidingControl: Bool)
    }

    private let recognizer: GestureRecognizer
    private let preferences: Preferences
    private var drag = Drag.none

    init(recognizer: GestureRecognizer, preferences: Preferences) {
        self.recognizer = recognizer
        self.preferences = preferences
    }

    func buttonDown(_ event: CGEvent) -> CGEvent? {
        let isHoldingControl = event.flags.contains(.maskControl)
        guard preferences.gestureSwitch.isActive(holdingControl: isHoldingControl) else {
            drag = .passedToApp(hidingControl: preferences.controlInverts && isHoldingControl)
            return passToApp(event)
        }
        drag = .gesture
        recognizer.begin(at: event.location)
        return nil
    }

    func dragged(_ event: CGEvent) -> CGEvent? {
        guard case .gesture = drag else { return passToApp(event) }
        recognizer.move(by: CGVector(
            dx: event.getDoubleValueField(.mouseEventDeltaX),
            dy: event.getDoubleValueField(.mouseEventDeltaY)
        ))
        return nil
    }

    func buttonUp(_ event: CGEvent) -> CGEvent? {
        defer { drag = .none }
        guard case .gesture = drag else { return passToApp(event) }
        let wasGesture = recognizer.end()
        if !wasGesture { replayClick(at: event.location) }
        return nil
    }

    /// Control was only pressed to pause the gestures, so the app must not see it.
    private func passToApp(_ event: CGEvent) -> CGEvent {
        if case .passedToApp(hidingControl: true) = drag { event.flags.remove(.maskControl) }
        return event
    }

    /// The original click was hidden while waiting to see if it became a gesture.
    private func replayClick(at point: CGPoint) {
        for type in [CGEventType.otherMouseDown, .otherMouseUp] {
            CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: point, mouseButton: .center)?
                .postAsSynthetic()
        }
    }
}
