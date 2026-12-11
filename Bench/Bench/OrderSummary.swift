struct OrderSummary {
    var order: Order

    var headline: String {
        if order.status == .cancelled {
            return "Order \(order.id) was cancelled"
        }
        if order.lines.count == 1 {
            return "Order \(order.id): one item"
        }
        return "Order \(order.id): \(order.lines.count) items"
    }

    var showsCouponBadge: Bool {
        order.couponCode != nil && order.status != .cancelled
    }
}
