/// What a drag does, or why it does nothing.
public enum GestureAction: CaseIterable {
    case previousDesktop, nextDesktop
    case openMissionControl, openAppWindows
    case closeAppWindows, backToDesktop, backToApp
    // Unavailable: shown dimmed so the user knows why nothing happens.
    case noPreviousDesktop, noNextDesktop
    case alreadyInMissionControl, alreadyInAppWindows
    case blockedByFullScreen

    public init(direction: Direction, state: DesktopState) {
        switch state.overlay {
        case .nothing: self = Self.fromDesktop(direction, state)
        case .missionControl: self = Self.fromMissionControl(direction, state)
        case .appWindows: self = direction == .up ? .closeAppWindows : .alreadyInAppWindows
        }
    }

    /// The system shortcut that performs the action, or `nil` if it is unavailable.
    public var shortcut: SystemShortcut? {
        switch self {
        case .previousDesktop: return .controlLeft
        case .nextDesktop: return .controlRight
        case .openMissionControl: return .controlUp
        // Control-Down also closes both overlays. Escape would be ignored while they are still opening.
        case .openAppWindows, .closeAppWindows, .backToDesktop, .backToApp: return .controlDown
        case .noPreviousDesktop, .noNextDesktop, .alreadyInMissionControl,
             .alreadyInAppWindows, .blockedByFullScreen: return nil
        }
    }

    public var isAvailable: Bool { shortcut != nil }

    /// macOS drops shortcuts sent while these animations run, and queues desktop changes.
    var needsPauseAfterwards: Bool {
        switch self {
        case .previousDesktop, .nextDesktop, .closeAppWindows, .backToDesktop, .backToApp: return true
        default: return false
        }
    }

    private static func fromDesktop(_ direction: Direction, _ state: DesktopState) -> GestureAction {
        switch direction {
        case .left, .right: return sideways(direction, state)
        case .up: return .openMissionControl
        case .down: return state.isFullScreen ? .blockedByFullScreen : .openAppWindows
        }
    }

    private static func fromMissionControl(_ direction: Direction, _ state: DesktopState) -> GestureAction {
        switch direction {
        case .left, .right: return sideways(direction, state)
        case .up: return .alreadyInMissionControl
        case .down: return state.isFullScreen ? .backToApp : .backToDesktop
        }
    }

    private static func sideways(_ direction: Direction, _ state: DesktopState) -> GestureAction {
        if direction == .left {
            return state.spaces?.hasPrevious ?? true ? .previousDesktop : .noPreviousDesktop
        }
        return state.spaces?.hasNext ?? true ? .nextDesktop : .noNextDesktop
    }
}

/// The macOS keyboard shortcuts the gestures rely on.
public enum SystemShortcut {
    case controlLeft, controlRight, controlUp, controlDown
}
