import AppKit
import ApplicationServices
import MiddleSpacesCore

/// Finds out what is open by looking at the Dock, the process that draws Mission Control.
/// While they are open, it has an accessibility group for Mission Control or for the app windows.
final class DockReader {
    private enum GroupIdentifier {
        static let missionControl = "mc"
        static let appWindows = "appexpose"
    }

    /// Keeps a busy Dock from freezing the mouse.
    private static let timeout: Float = 0.1

    private var cachedDock: (pid: pid_t, element: AXUIElement)?

    /// `nil` if the Dock does not answer.
    func readOverlay() -> Overlay? {
        guard let dock = dockElement(),
              let groups = attribute(kAXChildrenAttribute, of: dock) as? [AXUIElement] else { return nil }
        for group in groups {
            switch attribute(kAXIdentifierAttribute, of: group) as? String {
            case GroupIdentifier.missionControl: return .missionControl
            case GroupIdentifier.appWindows: return .appWindows
            default: continue
            }
        }
        return .nothing
    }

    /// The Dock can restart, so its process is checked every time.
    private func dockElement() -> AXUIElement? {
        guard let dock = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first
        else { return nil }
        if let cachedDock, cachedDock.pid == dock.processIdentifier { return cachedDock.element }

        let element = AXUIElementCreateApplication(dock.processIdentifier)
        AXUIElementSetMessagingTimeout(element, Self.timeout)
        cachedDock = (dock.processIdentifier, element)
        return element
    }

    private func attribute(_ name: String, of element: AXUIElement) -> CFTypeRef? {
        var value: CFTypeRef?
        AXUIElementCopyAttributeValue(element, name as CFString, &value)
        return value
    }
}
