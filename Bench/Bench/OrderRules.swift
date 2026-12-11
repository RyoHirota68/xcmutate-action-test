/// What a customer may still do with an order.
enum OrderRules {
    static func canCancel(_ order: Order) -> Bool {
        order.status == .draft || order.status == .placed
    }

    static func canEditLines(_ order: Order) -> Bool {
        order.status == .draft
    }

    static func canReturn(_ order: Order) -> Bool {
        order.status == .delivered && order.payment != .cashOnDelivery
    }

    static func needsInvoiceAddress(_ order: Order) -> Bool {
        order.payment == .invoice || order.isBusinessCustomer
    }

    static func isFinal(_ order: Order) -> Bool {
        order.status == .delivered || order.status == .cancelled
    }

    static func canTrack(_ order: Order) -> Bool {
        order.status == .shipped
    }

    static func hasGiftWrap(_ order: Order) -> Bool {
        order.lines.contains { $0.giftWrapped == true }
    }

    /// Ten items or more, or any order of a business customer, get the bulk price.
    static func qualifiesForBulkPrice(_ order: Order) -> Bool {
        let quantity = order.lines.reduce(0) { $0 + $1.quantity }
        return quantity >= 10 || order.isBusinessCustomer
    }
}
