/// What macOS is showing on top of the desktop.
public enum Overlay {
    case nothing, missionControl, appWindows
}

/// The row of spaces (desktops and full-screen apps) of one display.
public struct SpaceLayout: Equatable {
    public private(set) var currentIndex: Int
    private let fullScreenFlags: [Bool]

    /// - Parameter fullScreenFlags: one value per space, `true` if it holds a full-screen app.
    public init?(currentIndex: Int, fullScreenFlags: [Bool]) {
        guard fullScreenFlags.indices.contains(currentIndex) else { return nil }
        self.currentIndex = currentIndex
        self.fullScreenFlags = fullScreenFlags
    }

    public var hasPrevious: Bool { currentIndex > 0 }
    public var hasNext: Bool { currentIndex < fullScreenFlags.count - 1 }
    public var isFullScreen: Bool { fullScreenFlags[currentIndex] }

    mutating func moveToPrevious() {
        if hasPrevious { currentIndex -= 1 }
    }

    mutating func moveToNext() {
        if hasNext { currentIndex += 1 }
    }
}

/// Everything needed to decide what a drag can do right now.
public struct DesktopState: Equatable {
    public var overlay: Overlay
    /// `nil` when macOS does not report the spaces. Moving sideways is then always allowed.
    public var spaces: SpaceLayout?

    public init(overlay: Overlay = .nothing, spaces: SpaceLayout? = nil) {
        self.overlay = overlay
        self.spaces = spaces
    }

    var isFullScreen: Bool { spaces?.isFullScreen ?? false }

    /// Predicts the state after `action`, because macOS takes a moment to report it.
    mutating func apply(_ action: GestureAction) {
        switch action {
        case .previousDesktop: spaces?.moveToPrevious()
        case .nextDesktop: spaces?.moveToNext()
        case .openMissionControl: overlay = .missionControl
        case .openAppWindows: overlay = .appWindows
        case .closeAppWindows, .backToDesktop, .backToApp: overlay = .nothing
        case .noPreviousDesktop, .noNextDesktop, .alreadyInMissionControl,
             .alreadyInAppWindows, .blockedByFullScreen: break
        }
    }
}
