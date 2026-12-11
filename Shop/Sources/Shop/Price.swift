public func isExpensive(_ price: Int) -> Bool {
    price > 100
}

public func label(for price: Int) -> String {
    isExpensive(price) ? "premium" : "standard"
}

public func shippingFee(for price: Int) -> Int {
    price >= 50 ? 0 : 5
}
