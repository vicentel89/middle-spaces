import AppKit

/// Tells when the Control key is pressed or released, in any app.
/// macOS only reports other apps' keys once the Accessibility permission is granted.
final class ControlKeyMonitor {
    private let onChange: (_ isPressed: Bool) -> Void
    private var monitors: [Any] = []
    private var isPressed = false

    init(onChange: @escaping (_ isPressed: Bool) -> Void) {
        self.onChange = onChange
    }

    func start() {
        let global = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.update(event)
        }
        let local = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.update(event)
            return event
        }
        monitors = [global, local].compactMap { $0 }
    }

    deinit {
        monitors.forEach(NSEvent.removeMonitor)
    }

    private func update(_ event: NSEvent) {
        let isPressed = event.modifierFlags.contains(.control)
        guard isPressed != self.isPressed else { return }
        self.isPressed = isPressed
        onChange(isPressed)
    }
}
