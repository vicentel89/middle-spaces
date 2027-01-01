import XCTest
@testable import MiddleSpacesCore

final class GestureSwitchTests: XCTestCase {
    func testControlPausesTheGesturesWhenTheyAreOn() {
        let gestures = GestureSwitch(isOn: true, controlInverts: true)
        XCTAssertTrue(gestures.isActive(holdingControl: false))
        XCTAssertFalse(gestures.isActive(holdingControl: true))
    }

    func testControlTurnsTheGesturesOnWhenTheyAreOff() {
        let gestures = GestureSwitch(isOn: false, controlInverts: true)
        XCTAssertFalse(gestures.isActive(holdingControl: false))
        XCTAssertTrue(gestures.isActive(holdingControl: true))
    }

    func testControlDoesNothingIfTheOptionIsOff() {
        XCTAssertTrue(GestureSwitch(isOn: true, controlInverts: false).isActive(holdingControl: true))
        XCTAssertFalse(GestureSwitch(isOn: false, controlInverts: false).isActive(holdingControl: true))
    }
}
