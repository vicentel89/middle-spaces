/// Every text of the interface. Adding a field makes the compiler ask for it in every language.
public struct Strings {
    // Gesture indicator
    public let previousDesktop: String
    public let nextDesktop: String
    public let noMoreDesktops: String
    public let missionControl: String
    public let appWindows: String
    public let closeAppWindows: String
    public let backToDesktop: String
    public let backToApp: String
    public let fullScreen: String

    // Menu
    public let gesturesEnabled: String
    public let pauseWithControl: String
    public let enableWithControl: String
    public let showIndicator: String
    public let openAtLogin: String
    public let language: String
    public let accessibilityNeeded: String
    public let quit: String
    public let loginItemError: String

    public func title(for action: GestureAction) -> String {
        switch action {
        case .previousDesktop: return previousDesktop
        case .nextDesktop: return nextDesktop
        case .noPreviousDesktop, .noNextDesktop: return noMoreDesktops
        case .openMissionControl, .alreadyInMissionControl: return missionControl
        case .openAppWindows, .alreadyInAppWindows: return appWindows
        case .closeAppWindows: return closeAppWindows
        case .backToDesktop: return backToDesktop
        case .backToApp: return backToApp
        case .blockedByFullScreen: return fullScreen
        }
    }
}
