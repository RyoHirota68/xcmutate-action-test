import XCTest
@testable import Bench

final class OrderSummaryTests: XCTestCase {
    func testHeadline() {
        XCTAssertEqual(OrderSummary(order: order()).headline, "Order T-1: one item")
        XCTAssertEqual(OrderSummary(order: order(status: .cancelled)).headline, "Order T-1 was cancelled")
    }

    func testCouponBadge() {
        XCTAssertTrue(OrderSummary(order: order(coupon: "SPRING")).showsCouponBadge)
        XCTAssertFalse(OrderSummary(order: order()).showsCouponBadge)
    }
}
