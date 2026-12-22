public enum Direction: CaseIterable {
    case left, right, up, down

    /// The dominant direction of a movement, or `nil` if there was none. Positive `y` points down.
    init?(x: Double, y: Double) {
        guard x != 0 || y != 0 else { return nil }
        if abs(x) >= abs(y) {
            self = x < 0 ? .left : .right
        } else {
            self = y < 0 ? .up : .down
        }
    }

    public var isHorizontal: Bool { self == .left || self == .right }
}
