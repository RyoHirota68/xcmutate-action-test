public func isExpensive(_ price: Int) -> Bool {
    price > 100
}

public func label(for price: Int) -> String {
    isExpensive(price) ? "premium" : "standard"
}

public func shipsFree(_ price: Int, isMember: Bool) -> Bool {
    isMember || price >= 50
}
