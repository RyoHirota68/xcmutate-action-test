import XCTest
@testable import Bench

final class ShippingTests: XCTestCase {
    func testDomesticCardOrderGetsEveryOption() {
        XCTAssertEqual(Shipping.options(for: order()), [.standard, .express, .pickup])
    }

    func testAbroadOnlyStandard() {
        XCTAssertEqual(Shipping.options(for: order(country: "FR")), [.standard])
    }

    func testCashOnDeliveryHasNoExpress() {
        XCTAssertFalse(Shipping.allowsExpress(order(payment: .cashOnDelivery)))
    }

    func testBusinessCustomersCannotPickUp() {
        XCTAssertFalse(Shipping.allowsPickup(order(business: true)))
    }

    func testCustomsForm() {
        XCTAssertTrue(Shipping.needsCustomsForm(order(country: "FR")))
    }
}
