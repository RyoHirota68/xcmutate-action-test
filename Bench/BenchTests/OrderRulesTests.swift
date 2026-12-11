import XCTest
@testable import Bench

final class OrderRulesTests: XCTestCase {
    func testDraftAndPlacedOrdersCanBeCancelled() {
        XCTAssertTrue(OrderRules.canCancel(order(status: .draft)))
        XCTAssertTrue(OrderRules.canCancel(order(status: .placed)))
    }

    func testShippedOrdersCannotBeCancelled() {
        XCTAssertFalse(OrderRules.canCancel(order(status: .shipped)))
    }

    func testOnlyDraftsCanBeEdited() {
        XCTAssertTrue(OrderRules.canEditLines(order(status: .draft)))
        XCTAssertFalse(OrderRules.canEditLines(order(status: .placed)))
    }

    func testDeliveredCardOrdersCanBeReturned() {
        XCTAssertTrue(OrderRules.canReturn(order(status: .delivered, payment: .card)))
    }

    func testCashOnDeliveryCannotBeReturned() {
        XCTAssertFalse(OrderRules.canReturn(order(status: .delivered, payment: .cashOnDelivery)))
    }

    func testInvoiceNeedsAnAddress() {
        XCTAssertTrue(OrderRules.needsInvoiceAddress(order(payment: .invoice)))
        XCTAssertFalse(OrderRules.needsInvoiceAddress(order(payment: .card)))
    }

    func testFinalStates() {
        XCTAssertTrue(OrderRules.isFinal(order(status: .delivered)))
        XCTAssertTrue(OrderRules.isFinal(order(status: .cancelled)))
        XCTAssertFalse(OrderRules.isFinal(order(status: .shipped)))
    }

    func testTracking() {
        XCTAssertTrue(OrderRules.canTrack(order(status: .shipped)))
    }

    func testGiftWrap() {
        let wrapped = OrderLine(sku: "CUP", quantity: 1, giftWrapped: true)
        XCTAssertTrue(OrderRules.hasGiftWrap(order(lines: [wrapped])))
    }

    func testBulkPrice() {
        let crate = OrderLine(sku: "TEA", quantity: 12, giftWrapped: false)
        XCTAssertTrue(OrderRules.qualifiesForBulkPrice(order(lines: [crate])))
        XCTAssertFalse(OrderRules.qualifiesForBulkPrice(order()))
    }
}
