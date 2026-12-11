enum OrderStatus: Equatable {
    case draft
    case placed
    case shipped
    case delivered
    case cancelled
}

enum PaymentMethod: Equatable {
    case card
    case invoice
    case cashOnDelivery
}

struct OrderLine: Equatable {
    var sku: String
    var quantity: Int
    var giftWrapped: Bool
}

struct Order: Equatable {
    var id: String
    var status: OrderStatus
    var payment: PaymentMethod
    var lines: [OrderLine]
    var country: String
    var isBusinessCustomer: Bool
    var couponCode: String?

    static let sample = Order(
        id: "A-1",
        status: .placed,
        payment: .card,
        lines: [OrderLine(sku: "TEA", quantity: 2, giftWrapped: false)],
        country: "JP",
        isBusinessCustomer: false,
        couponCode: nil
    )
}
