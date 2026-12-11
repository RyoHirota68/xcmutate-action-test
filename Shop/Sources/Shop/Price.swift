public func isExpensive(_ price: Int) -> Bool {
    price > 100
}

public func label(for price: Int) -> String {
    isExpensive(price) ? "premium" : "standard"
}

public func discounted(_ price: Int, member: Bool) -> Int {
    if member && price >= 1000 {
        return price - price / 10
    }
    return price
}
