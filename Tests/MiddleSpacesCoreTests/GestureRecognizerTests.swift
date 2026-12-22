import XCTest
@testable import MiddleSpacesCore

final class GestureRecognizerTests: XCTestCase {
    private var system: FakeSystem!
    private var recognizer: GestureRecognizer!

    override func setUp() {
        let system = FakeSystem()
        self.system = system
        recognizer = GestureRecognizer(desktop: system, shortcuts: system, feedback: system, now: { system.time })
    }

    func testAMovementOfAFewPixelsIsAClick() {
        recognizer.begin(at: .zero)
        drag(x: 4)
        XCTAssertNil(system.lastReport)
        XCTAssertFalse(recognizer.end())
        XCTAssertEqual(system.sent, [])
    }

    func testProgressGrowsUntilTheActionTriggers() {
        recognizer.begin(at: .zero)
        drag(x: 30)
        XCTAssertEqual(system.lastReport, .init(direction: .right, action: .nextDesktop, progress: 0.5))
        XCTAssertEqual(system.sent, [])
        drag(x: 30)
        XCTAssertEqual(system.sent, [.controlRight])
        XCTAssertTrue(recognizer.end())
    }

    func testAFastSwipeMovesOnlyOneDesktop() {
        recognizer.begin(at: .zero)
        for _ in 0..<10 { drag(x: 60) }
        XCTAssertEqual(system.sent, [.controlRight])
    }

    func testDesktopsCanBeChainedAfterThePauseUntilTheLastOne() {
        recognizer.begin(at: .zero)
        for _ in 0..<4 {
            drag(x: 60)
            system.time += 0.41
        }
        XCTAssertEqual(system.sent, [.controlRight, .controlRight])
        XCTAssertEqual(system.lastReport, .init(direction: .right, action: .noNextDesktop, progress: 0))
    }

    func testDraggingUpAgainDoesNotCloseMissionControl() {
        recognizer.begin(at: .zero)
        for _ in 0..<5 { drag(y: -60) }
        XCTAssertEqual(system.sent, [.controlUp])
        XCTAssertEqual(system.lastReport, .init(direction: .up, action: .alreadyInMissionControl, progress: 0))
    }

    func testAFastDownAndUpClosesTheAppWindows() {
        recognizer.begin(at: .zero)
        drag(y: 60)
        system.time += 0.03
        drag(y: -60)
        XCTAssertEqual(system.sent, [.controlDown, .controlDown])
    }

    func testMovementIsIgnoredWhileAnOverlayCloses() {
        system.overlay = .missionControl
        recognizer.begin(at: .zero)
        drag(y: 60)
        system.overlay = .nothing
        drag(y: 60)
        XCTAssertEqual(system.sent, [.controlDown])
        system.time += 0.41
        drag(y: 60)
        XCTAssertEqual(system.sent, [.controlDown, .controlDown])
    }

    func testANewDragKnowsWhatIsAlreadyOpen() {
        system.overlay = .appWindows
        recognizer.begin(at: .zero)
        drag(y: -30)
        XCTAssertEqual(system.lastReport?.action, .closeAppWindows)
    }

    func testNoticesAnOverlayClosedByOtherMeans() {
        system.overlay = .missionControl
        recognizer.begin(at: .zero)
        system.overlay = .nothing
        system.time += 0.11
        drag(y: -30)
        XCTAssertEqual(system.lastReport?.action, .openMissionControl)
    }

    func testKeepsTheLastKnownOverlayIfMacOSDoesNotAnswer() {
        system.overlay = .missionControl
        recognizer.begin(at: .zero)
        system.overlay = nil
        system.time += 0.11
        drag(y: 30)
        XCTAssertEqual(system.lastReport?.action, .backToDesktop)
    }

    private func drag(x: Double = 0, y: Double = 0) {
        recognizer.move(by: CGVector(dx: x, dy: y))
    }
}

/// Stands in for macOS and the indicator. Starts on the first of three desktops.
private final class FakeSystem: DesktopReading, ShortcutSending, GestureFeedback {
    struct Report: Equatable {
        let direction: Direction
        let action: GestureAction
        let progress: Double
    }

    var time: TimeInterval = 100
    var overlay: Overlay? = .nothing
    private(set) var sent: [SystemShortcut] = []
    private(set) var lastReport: Report?

    func readOverlay() -> Overlay? { overlay }
    func readSpaces(at point: CGPoint) -> SpaceLayout? {
        SpaceLayout(currentIndex: 0, fullScreenFlags: [false, false, false])
    }
    func send(_ shortcut: SystemShortcut) { sent.append(shortcut) }
    func gestureDidBegin() {}
    func gestureDidChange(direction: Direction, action: GestureAction, progress: Double) {
        lastReport = Report(direction: direction, action: action, progress: progress)
    }
    func gestureDidEnd() {}
}
