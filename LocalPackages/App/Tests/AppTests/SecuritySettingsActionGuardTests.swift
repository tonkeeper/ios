@testable import App
import XCTest

final class SecuritySettingsActionGuardTests: XCTestCase {
    func testOnePendingActionPerOwner() throws {
        let guardState = SecuritySettingsActionGuard()
        let finish = try XCTUnwrap(guardState.acquire())
        XCTAssertNil(guardState.acquire())
        finish()
        XCTAssertNotNil(guardState.acquire())
    }

    func testStaleReleaseCannotReleaseLaterAction() throws {
        let guardState = SecuritySettingsActionGuard()
        let first = try XCTUnwrap(guardState.acquire())
        first()
        let second = try XCTUnwrap(guardState.acquire())
        first()
        XCTAssertNil(guardState.acquire())
        second()
        XCTAssertNotNil(guardState.acquire())
    }

    func testSeparateOwnersDoNotShareBusyState() {
        let first = SecuritySettingsActionGuard()
        let second = SecuritySettingsActionGuard()
        XCTAssertNotNil(first.acquire())
        XCTAssertNotNil(second.acquire())
    }
}
