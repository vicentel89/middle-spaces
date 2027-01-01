import Foundation
import MiddleSpacesCore

/// The user's settings, kept between launches.
final class Preferences {
    private enum Key {
        static let gesturesEnabled = "enabled"
        static let controlInverts = "ctrlInverts"
        static let showsIndicator = "showsIndicator"
        static let language = "language"
        static let didApplyLoginDefault = "didApplyLoginDefault"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            Key.gesturesEnabled: true, Key.controlInverts: true, Key.showsIndicator: true,
        ])
    }

    var gesturesEnabled: Bool {
        get { defaults.bool(forKey: Key.gesturesEnabled) }
        set { defaults.set(newValue, forKey: Key.gesturesEnabled) }
    }

    /// Holding Control pauses the gestures, or turns them on if they are paused.
    var controlInverts: Bool {
        get { defaults.bool(forKey: Key.controlInverts) }
        set { defaults.set(newValue, forKey: Key.controlInverts) }
    }

    var gestureSwitch: GestureSwitch {
        GestureSwitch(isOn: gesturesEnabled, controlInverts: controlInverts)
    }

    /// The gestures work the same without the indicator.
    var showsIndicator: Bool {
        get { defaults.bool(forKey: Key.showsIndicator) }
        set { defaults.set(newValue, forKey: Key.showsIndicator) }
    }

    /// Opening at login is on by default, but only the first time, so turning it off lasts.
    var didApplyLoginDefault: Bool {
        get { defaults.bool(forKey: Key.didApplyLoginDefault) }
        set { defaults.set(newValue, forKey: Key.didApplyLoginDefault) }
    }

    /// Follows the system until the user picks one.
    var language: Language {
        get { defaults.string(forKey: Key.language).flatMap(Language.init(rawValue:)) ?? .preferred() }
        set { defaults.set(newValue.rawValue, forKey: Key.language) }
    }
}
