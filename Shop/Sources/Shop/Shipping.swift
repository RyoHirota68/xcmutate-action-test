/// Orders over this total ship for free.
public let freeShippingThreshold = 50

public func shipsFree(total: Int) -> Bool {
    total > freeShippingThreshold
}
