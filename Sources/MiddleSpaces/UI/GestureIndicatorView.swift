import AppKit
import MiddleSpacesCore

/// Draws the capsule: an icon and a title over a gradient that fills toward the drag.
final class GestureIndicatorView: NSVisualEffectView {
    private enum Metrics {
        static let height: CGFloat = 38
        static let minimumWidth: CGFloat = 210
        /// Room for the icon and the margins around the title.
        static let horizontalPadding: CGFloat = 64
        static let unavailableAlpha: CGFloat = 0.45
        static let titleFont = NSFont.systemFont(ofSize: 13, weight: .medium)
    }

    private let icon = NSImageView()
    private let title = NSTextField(labelWithString: "")
    private let stack = NSStackView()
    private let gradientHost = NSView()
    private let gradient = CAGradientLayer()

    /// Fits the longest title of the language, so the capsule never resizes during a drag.
    static func size(for language: Language) -> NSSize {
        let widths = GestureAction.allCases.map { action in
            (language.strings.title(for: action) as NSString).size(withAttributes: [.font: Metrics.titleFont]).width
        }
        let width = (widths.max() ?? 0).rounded(.up) + Metrics.horizontalPadding
        return NSSize(width: max(Metrics.minimumWidth, width), height: Metrics.height)
    }

    override var userInterfaceLayoutDirection: NSUserInterfaceLayoutDirection {
        didSet { stack.userInterfaceLayoutDirection = userInterfaceLayoutDirection }
    }

    init() {
        super.init(frame: .zero)
        setUpBackground()
        setUpGradient()
        setUpContent()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Not used from a nib") }

    func update(action: GestureAction, title text: String) {
        icon.image = NSImage(systemSymbolName: action.symbolName, accessibilityDescription: nil)
        title.stringValue = text
        let alpha = action.isAvailable ? 1 : Metrics.unavailableAlpha
        icon.alphaValue = alpha
        title.alphaValue = alpha
    }

    /// Grows the gradient from the opposite edge, with its bright side ahead.
    func fill(toward direction: Direction, progress: Double) {
        let filled = CGSize(width: bounds.width * progress, height: bounds.height * progress)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        switch direction {
        case .left:
            gradient.frame = CGRect(x: bounds.width - filled.width, y: 0, width: filled.width, height: bounds.height)
            setGradient(from: CGPoint(x: 1, y: 0.5), to: CGPoint(x: 0, y: 0.5))
        case .right:
            gradient.frame = CGRect(x: 0, y: 0, width: filled.width, height: bounds.height)
            setGradient(from: CGPoint(x: 0, y: 0.5), to: CGPoint(x: 1, y: 0.5))
        case .up:
            gradient.frame = CGRect(x: 0, y: 0, width: bounds.width, height: filled.height)
            setGradient(from: CGPoint(x: 0.5, y: 0), to: CGPoint(x: 0.5, y: 1))
        case .down:
            gradient.frame = CGRect(x: 0, y: bounds.height - filled.height, width: bounds.width, height: filled.height)
            setGradient(from: CGPoint(x: 0.5, y: 1), to: CGPoint(x: 0.5, y: 0))
        }
        CATransaction.commit()
    }

    private func setGradient(from start: CGPoint, to end: CGPoint) {
        gradient.startPoint = start
        gradient.endPoint = end
    }

    private func setUpBackground() {
        material = .hudWindow
        state = .active
        blendingMode = .behindWindow
        appearance = NSAppearance(named: .vibrantDark)
        wantsLayer = true
        layer?.cornerRadius = Metrics.height / 2
        layer?.masksToBounds = true
    }

    private func setUpGradient() {
        gradient.colors = [0.04, 0.38].map { NSColor.white.withAlphaComponent($0).cgColor }
        gradientHost.wantsLayer = true
        gradientHost.layer?.addSublayer(gradient)
        gradientHost.autoresizingMask = [.width, .height]
        addSubview(gradientHost)
    }

    private func setUpContent() {
        icon.symbolConfiguration = .init(pointSize: 13, weight: .semibold)
        icon.contentTintColor = .white
        title.font = Metrics.titleFont
        title.textColor = .white

        stack.setViews([icon, title], in: .center)
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])
    }
}

private extension GestureAction {
    var symbolName: String {
        switch self {
        case .previousDesktop, .noPreviousDesktop: return "chevron.left.2"
        case .nextDesktop, .noNextDesktop: return "chevron.right.2"
        case .openMissionControl, .alreadyInMissionControl: return "rectangle.3.group"
        case .openAppWindows, .alreadyInAppWindows: return "macwindow.on.rectangle"
        case .closeAppWindows: return "xmark"
        case .backToDesktop, .backToApp: return "rectangle.inset.filled"
        case .blockedByFullScreen: return "arrow.up.left.and.arrow.down.right"
        }
    }
}
