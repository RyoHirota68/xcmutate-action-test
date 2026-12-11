/// Members and customers with a coupon pay no shipping.
public func hasFreeShipping(isMember: Bool, hasCoupon: Bool) -> Bool { isMember || hasCoupon }
