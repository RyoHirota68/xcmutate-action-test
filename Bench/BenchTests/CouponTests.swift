import XCTest
@testable import Bench

final class CouponTests: XCTestCase {
    let spring = Coupon(code: "SPRING", businessOnly: false, domesticOnly: true, stackable: true)
    let partner = Coupon(code: "PARTNER", businessOnly: true, domesticOnly: false, stackable: true)

    func testMatchingCodeApplies() {
        XCTAssertTrue(CouponRules.applies(spring, to: order(coupon: "SPRING")))
    }

    func testOtherCodeDoesNotApply() {
        XCTAssertFalse(CouponRules.applies(spring, to: order(coupon: "AUTUMN")))
    }

    func testDomesticCouponAbroad() {
        XCTAssertFalse(CouponRules.applies(spring, to: order(country: "FR", coupon: "SPRING")))
    }

    func testBusinessCoupon() {
        XCTAssertTrue(CouponRules.applies(partner, to: order(business: true, coupon: "PARTNER")))
    }

    func testStackableCouponsCombine() {
        XCTAssertTrue(CouponRules.canCombine(spring, partner))
        XCTAssertFalse(CouponRules.canCombine(spring, spring))
    }

    func testNormalizedCode() {
        XCTAssertEqual(CouponRules.normalized("spring"), "SPRING")
        XCTAssertNil(CouponRules.normalized(""))
    }
}
