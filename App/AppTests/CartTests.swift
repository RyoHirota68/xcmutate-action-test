import XCTest
@testable import App

final class CartTests: XCTestCase {
    func testSmallCart() {
        XCTAssertEqual(Cart(prices: [300, 200]).total, 500)
    }

    func testDiscount() {
        XCTAssertEqual(Cart(prices: [2000]).total, 1800)
    }

    func testShipping() {
        XCTAssertEqual(Cart(prices: [600]).shipping, 0)
        XCTAssertEqual(Cart(prices: [100]).shipping, 50)
    }
}
