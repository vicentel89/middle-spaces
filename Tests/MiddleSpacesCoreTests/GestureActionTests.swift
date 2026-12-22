import XCTest
@testable import MiddleSpacesCore

final class GestureActionTests: XCTestCase {
    private let middleDesktop = SpaceLayout(currentIndex: 1, fullScreenFlags: [false, false, false])
    private let fullScreenApp = SpaceLayout(currentIndex: 1, fullScreenFlags: [false, true, false])

    func testFromTheDesktop() {
        let state = DesktopState(spaces: middleDesktop)
        assertActions(in: state, left: .previousDesktop, right: .nextDesktop, up: .openMissionControl, down: .openAppWindows)
    }

    func testFromAFullScreenAppAppWindowsAreBlocked() {
        let state = DesktopState(spaces: fullScreenApp)
        assertActions(in: state, left: .previousDesktop, right: .nextDesktop, up: .openMissionControl, down: .blockedByFullScreen)
    }

    func testFromMissionControl() {
        let state = DesktopState(overlay: .missionControl, spaces: middleDesktop)
        assertActions(in: state, left: .previousDesktop, right: .nextDesktop, up: .alreadyInMissionControl, down: .backToDesktop)
    }

    func testFromMissionControlOverAFullScreenApp() {
        let state = DesktopState(overlay: .missionControl, spaces: fullScreenApp)
        XCTAssertEqual(GestureAction(direction: .down, state: state), .backToApp)
    }

    func testFromAppWindowsOnlyClosingIsPossible() {
        let state = DesktopState(overlay: .appWindows, spaces: middleDesktop)
        assertActions(in: state, left: .alreadyInAppWindows, right: .alreadyInAppWindows, up: .closeAppWindows, down: .alreadyInAppWindows)
    }

    func testStopsAtTheFirstAndLastDesktop() {
        let first = DesktopState(spaces: SpaceLayout(currentIndex: 0, fullScreenFlags: [false, false]))
        let last = DesktopState(spaces: SpaceLayout(currentIndex: 1, fullScreenFlags: [false, false]))
        XCTAssertEqual(GestureAction(direction: .left, state: first), .noPreviousDesktop)
        XCTAssertEqual(GestureAction(direction: .right, state: last), .noNextDesktop)
    }

    func testUnknownSpacesNeverBlockMovingSideways() {
        XCTAssertEqual(GestureAction(direction: .left, state: DesktopState()), .previousDesktop)
        XCTAssertEqual(GestureAction(direction: .right, state: DesktopState()), .nextDesktop)
    }

    private func assertActions(
        in state: DesktopState, left: GestureAction, right: GestureAction, up: GestureAction, down: GestureAction,
        file: StaticString = #filePath, line: UInt = #line
    ) {
        let actions = [Direction.left, .right, .up, .down].map { GestureAction(direction: $0, state: state) }
        XCTAssertEqual(actions, [left, right, up, down], file: file, line: line)
    }
}
