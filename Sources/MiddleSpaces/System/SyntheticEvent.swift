import CoreGraphics

/// Marks the events the app creates, so its own event tap lets them through.
extension CGEvent {
    private static let marker: Int64 = 0x4D53_5043

    var isSynthetic: Bool { getIntegerValueField(.eventSourceUserData) == Self.marker }

    func postAsSynthetic() {
        setIntegerValueField(.eventSourceUserData, value: Self.marker)
        post(tap: .cghidEventTap)
    }
}
