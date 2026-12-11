import XCTest
@testable import Bench

final class PermissionsTests: XCTestCase {
    func testEditorsAndOwnersCanEdit() {
        XCTAssertTrue(Permissions.canEdit(account(role: .editor)))
        XCTAssertTrue(Permissions.canEdit(account(role: .owner)))
        XCTAssertFalse(Permissions.canEdit(account(role: .viewer)))
    }

    func testSuspendedAccountsCannotEdit() {
        XCTAssertFalse(Permissions.canEdit(account(role: .owner, suspended: true)))
    }

    func testVerifiedOwnersInvite() {
        XCTAssertTrue(Permissions.canInvite(account(role: .owner)))
        XCTAssertFalse(Permissions.canInvite(account(role: .editor)))
    }

    func testView() {
        XCTAssertTrue(Permissions.canView(account()))
        XCTAssertFalse(Permissions.canView(account(suspended: true)))
    }

    func testOwnersRemoveOthers() {
        let owner = account(email: "owner@example.com", role: .owner)
        XCTAssertTrue(Permissions.canRemove(owner, account()))
        XCTAssertFalse(Permissions.canRemove(owner, owner))
    }

    func testEmail() {
        XCTAssertTrue(Permissions.isValidEmail("aki@example.com"))
        XCTAssertFalse(Permissions.isValidEmail("example.com"))
    }

    func testDisplayName() {
        XCTAssertEqual(Permissions.displayName(account(name: "Aki")), "Aki")
        XCTAssertEqual(Permissions.displayName(account(name: "")), "aki@example.com")
    }
}
