/// Price after the bulk discount: 10% off when at least 10 items are bought.
public func discountedTotal(price: Int, quantity: Int) -> Int {
    let total = price * quantity
    if quantity >= 10 {
        return total - total / 10
    }
    return total
}
