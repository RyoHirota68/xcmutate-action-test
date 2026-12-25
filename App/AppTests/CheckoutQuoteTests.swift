import Testing
@testable import App

@Suite
struct CheckoutQuoteTests {
    struct PriceCase: Sendable {
        let subtotal: Int
        // Columns are (no offer, welcome, seasonal, credit).
        let guestDiscounts: [Int]
        let memberDiscounts: [Int]

        var cart: Cart {
            // The existing cart applies a 10% discount to merchandise prices of 1,000
            // cents or more. Each chosen subtotal can be represented exactly.
            let merchandise = subtotal < 1000 ? subtotal : subtotal + (subtotal - 1) / 9
            return Cart(prices: [merchandise])
        }
    }

    struct DeliveryCase: Sendable {
        let region: CheckoutRegion
        let method: DeliveryMethod
        let feeBelowThreshold: Int
        let feeAboveThreshold: Int
        let taxPercent: Int
    }

    struct Scenario: Sendable, CustomTestStringConvertible {
        let price: PriceCase
        let delivery: DeliveryCase
        let offer: CheckoutOffer
        let offerIndex: Int
        let isMember: Bool

        var testDescription: String {
            "\(price.subtotal) cents, \(delivery.region), \(delivery.method), \(offer), member: \(isMember)"
        }
    }

    static let prices: [PriceCase] = [
        .init(subtotal: 100, guestDiscounts: [0, 100, 10, 100], memberDiscounts: [5, 100, 14, 100]),
        .init(subtotal: 299, guestDiscounts: [0, 299, 29, 299], memberDiscounts: [14, 299, 42, 299]),
        .init(subtotal: 300, guestDiscounts: [0, 300, 30, 300], memberDiscounts: [15, 300, 43, 300]),
        .init(subtotal: 999, guestDiscounts: [0, 300, 99, 999], memberDiscounts: [49, 334, 144, 999]),
        .init(subtotal: 1000, guestDiscounts: [0, 300, 100, 1000], memberDiscounts: [50, 335, 145, 1000]),
        .init(subtotal: 4999, guestDiscounts: [0, 300, 499, 1000], memberDiscounts: [249, 534, 724, 1199]),
        .init(subtotal: 5001, guestDiscounts: [0, 300, 500, 1000], memberDiscounts: [250, 535, 725, 1200]),
        .init(subtotal: 12000, guestDiscounts: [0, 300, 1200, 1000], memberDiscounts: [600, 885, 1740, 1550]),
    ]

    static let deliveries: [DeliveryCase] = [
        .init(region: .domestic, method: .pickup, feeBelowThreshold: 0, feeAboveThreshold: 0, taxPercent: 8),
        .init(region: .domestic, method: .standard, feeBelowThreshold: 500, feeAboveThreshold: 0, taxPercent: 8),
        .init(region: .domestic, method: .express, feeBelowThreshold: 900, feeAboveThreshold: 900, taxPercent: 8),
        .init(region: .domestic, method: .scheduled, feeBelowThreshold: 700, feeAboveThreshold: 700, taxPercent: 8),
        .init(region: .international, method: .pickup, feeBelowThreshold: 0, feeAboveThreshold: 0, taxPercent: 0),
        .init(region: .international, method: .standard, feeBelowThreshold: 1200, feeAboveThreshold: 1200, taxPercent: 0),
        .init(region: .international, method: .express, feeBelowThreshold: 2000, feeAboveThreshold: 2000, taxPercent: 0),
        .init(region: .international, method: .scheduled, feeBelowThreshold: 1600, feeAboveThreshold: 1600, taxPercent: 0),
    ]

    static let scenarios: [Scenario] = prices.flatMap { price in
        deliveries.flatMap { delivery in
            [CheckoutOffer.none, .welcome, .seasonal, .credit].enumerated().flatMap { index, offer in
                [false, true].map { isMember in
                    Scenario(price: price, delivery: delivery, offer: offer, offerIndex: index, isMember: isMember)
                }
            }
        }
    }

    @Test(arguments: scenarios)
    func pricesCheckout(_ scenario: Scenario) {
        let quote = CheckoutQuote(
            cart: scenario.price.cart,
            region: scenario.delivery.region,
            delivery: scenario.delivery.method,
            offer: scenario.offer,
            isMember: scenario.isMember
        )
        let subtotal = scenario.price.subtotal
        let discounts = scenario.isMember ? scenario.price.memberDiscounts : scenario.price.guestDiscounts
        let discount = discounts[scenario.offerIndex]
        let taxable = subtotal - discount
        let shipping = subtotal < 5000 ? scenario.delivery.feeBelowThreshold : scenario.delivery.feeAboveThreshold
        let tax = taxable * scenario.delivery.taxPercent / 100

        #expect(quote.subtotal == subtotal)
        #expect(quote.discount == discount)
        #expect(quote.shipping == shipping)
        #expect(quote.tax == tax)
        #expect(quote.total == taxable + shipping + tax)
    }
}
