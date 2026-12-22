import CoreGraphics
import Foundation

/// Intercepts the middle button before any other app sees it.
final class MiddleButtonEventTap {
    private static let middleButton: Int64 = 2
    private static let eventTypes: [CGEventType] = [.otherMouseDown, .otherMouseDragged, .otherMouseUp]

    private let handler: MiddleButtonHandler
    private var tap: CFMachPort?

    init(handler: MiddleButtonHandler) {
        self.handler = handler
    }

    /// - Returns: `false` if macOS refused, usually because the Accessibility permission is missing.
    func start() -> Bool {
        let mask = Self.eventTypes.reduce(CGEventMask(0)) { $0 | (1 << $1.rawValue) }
        // The app keeps the tap for its whole life, so the callback can use an unretained reference.
        let reference = Unmanaged.passUnretained(self).toOpaque()
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: mask, callback: forwardToEventTap, userInfo: reference
        ) else { return false }

        self.tap = tap
        let source = CFMachPortCreateRunLoopSource(nil, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        return true
    }

    /// - Returns: the event other apps should receive, or `nil` to hide it from them.
    fileprivate func receive(_ event: CGEvent, type: CGEventType) -> CGEvent? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return event
        }
        guard !event.isSynthetic, event.getIntegerValueField(.mouseEventButtonNumber) == Self.middleButton
        else { return event }

        switch type {
        case .otherMouseDown: return handler.buttonDown(event)
        case .otherMouseDragged: return handler.dragged(event)
        case .otherMouseUp: return handler.buttonUp(event)
        default: return event
        }
    }
}

/// C callbacks cannot capture context, so the tap travels in `userInfo`.
private func forwardToEventTap(
    proxy: CGEventTapProxy, type: CGEventType, event: CGEvent, userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let userInfo else { return Unmanaged.passUnretained(event) }
    let eventTap = Unmanaged<MiddleButtonEventTap>.fromOpaque(userInfo).takeUnretainedValue()
    return eventTap.receive(event, type: type).map(Unmanaged.passUnretained)
}
