struct Coupon: Equatable {
    var code: String
    var businessOnly: Bool
    var domesticOnly: Bool
    var stackable: Bool
}

/// Whether a coupon applies to an order.
enum CouponRules {
    static func applies(_ coupon: Coupon, to order: Order) -> Bool {
        if coupon.businessOnly && !order.isBusinessCustomer {
            return false
        }
        if coupon.domesticOnly && order.country != "JP" {
            return false
        }
        return order.couponCode == coupon.code
    }

    static func canCombine(_ first: Coupon, _ second: Coupon) -> Bool {
        guard first.code != second.code else {
            return false
        }
        return first.stackable && second.stackable
    }

    static func normalized(_ code: String) -> String? {
        let trimmed = code.uppercased()
        if trimmed == "" || trimmed == "NONE" {
            return nil
        }
        return trimmed
    }
}
