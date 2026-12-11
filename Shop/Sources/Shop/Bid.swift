/// The higher of two bids. On a tie either bid is the answer.
public func higherBid(_ a: Int, _ b: Int) -> Int {
    a >= b ? a : b
}
