enum ShippingOption: Equatable {
    case standard
    case express
    case pickup
}

/// Which shipping options an order can use.
enum Shipping {
    static func isDomestic(_ order: Order) -> Bool {
        order.country == "JP"
    }

    /// Express takes at most 20 items.
    static func allowsExpress(_ order: Order) -> Bool {
        let quantity = order.lines.reduce(0) { $0 + $1.quantity }
        return isDomestic(order) && order.payment != .cashOnDelivery && quantity <= 20
    }

    static func allowsPickup(_ order: Order) -> Bool {
        isDomestic(order) && !order.isBusinessCustomer
    }

    static func options(for order: Order) -> [ShippingOption] {
        var options: [ShippingOption] = [.standard]
        if allowsExpress(order) {
            options.append(.express)
        }
        if allowsPickup(order) {
            options.append(.pickup)
        }
        return options
    }

    static func needsCustomsForm(_ order: Order) -> Bool {
        order.country != "JP" && order.country != ""
    }
}
