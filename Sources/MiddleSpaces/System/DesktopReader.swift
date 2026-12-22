import CoreGraphics
import MiddleSpacesCore

/// Asks macOS what is on screen.
struct DesktopReader: DesktopReading {
    private let dock = DockReader()

    func readOverlay() -> Overlay? { dock.readOverlay() }
    func readSpaces(at point: CGPoint) -> SpaceLayout? { WindowServer.readSpaces(at: point) }
}
