/// Orders of 50 or more ship free; smaller ones pay a flat fee of 5.
public func shippingFee(for total: Int) -> Int {
    total >= 50 ? 0 : 5
}
