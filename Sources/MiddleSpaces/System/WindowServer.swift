import ColorSync
import CoreGraphics
import Foundation
import MiddleSpacesCore

/// Reads the spaces through private macOS functions, because there is no public API for them.
/// If a future version changes the format, `readSpaces` returns `nil` and the gestures keep working.
enum WindowServer {
    private static let fullScreenSpaceType = 4

    /// The spaces of the display that contains `point`.
    static func readSpaces(at point: CGPoint) -> SpaceLayout? {
        guard let displays = CGSCopyManagedDisplaySpaces(CGSMainConnectionID())?.takeRetainedValue() as? [[String: Any]],
              let display = display(at: point, in: displays),
              let spaces = display["Spaces"] as? [[String: Any]],
              let currentSpace = display["Current Space"] as? [String: Any],
              let currentID = identifier(of: currentSpace),
              let currentIndex = spaces.firstIndex(where: { identifier(of: $0) == currentID })
        else { return nil }
        return SpaceLayout(
            currentIndex: currentIndex,
            fullScreenFlags: spaces.map { $0["type"] as? Int == fullScreenSpaceType }
        )
    }

    /// There is a single entry when all displays share the same spaces.
    private static func display(at point: CGPoint, in displays: [[String: Any]]) -> [String: Any]? {
        guard displays.count > 1, let uuid = displayUUID(at: point) else { return displays.first }
        return displays.first { $0["Display Identifier"] as? String == uuid } ?? displays.first
    }

    private static func displayUUID(at point: CGPoint) -> String? {
        var displayID: CGDirectDisplayID = 0
        var count: UInt32 = 0
        guard CGGetDisplaysWithPoint(point, 1, &displayID, &count) == .success, count > 0,
              let uuid = CGDisplayCreateUUIDFromDisplayID(displayID)?.takeRetainedValue() else { return nil }
        return CFUUIDCreateString(nil, uuid) as String
    }

    private static func identifier(of space: [String: Any]) -> Int? { space["ManagedSpaceID"] as? Int }
}

@_silgen_name("CGSMainConnectionID")
private func CGSMainConnectionID() -> Int32

@_silgen_name("CGSCopyManagedDisplaySpaces")
private func CGSCopyManagedDisplaySpaces(_ connection: Int32) -> Unmanaged<CFArray>?
