/// Members and orders of 50 or more ship for free; everyone else pays a flat fee of 5.
public func shippingFee(for total: Int, isMember: Bool) -> Int {
    if isMember || total >= 50 {
        return 0
    }
    return 5
}

public func totalWithShipping(_ total: Int, isMember: Bool) -> Int {
    total + shippingFee(for: total, isMember: isMember)
}
