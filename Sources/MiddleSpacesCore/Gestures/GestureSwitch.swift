/// Whether drags are gestures, depending on the user's settings and the Control key.
public struct GestureSwitch {
    public var isOn: Bool
    /// Holding Control does the opposite of `isOn`.
    public var controlInverts: Bool

    public init(isOn: Bool, controlInverts: Bool) {
        self.isOn = isOn
        self.controlInverts = controlInverts
    }

    public func isActive(holdingControl: Bool) -> Bool {
        isOn != (controlInverts && holdingControl)
    }
}
