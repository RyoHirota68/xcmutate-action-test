enum CheckoutRegion: Sendable {
    case domestic
    case international

    var taxPercent: Int {
        switch self {
        case .domestic: 8
        case .international: 0
        }
    }
}

enum DeliveryMethod: Sendable {
    case pickup
    case standard
    case express
    case scheduled

    func fee(subtotal: Int, region: CheckoutRegion) -> Int {
        switch self {
        case .pickup:
            return 0
        case .standard:
            if region == .international {
                return 1200
            }
            // Domestic standard delivery is free from $50.
            return subtotal >= 5000 ? 0 : 500
        case .express:
            return region == .domestic ? 900 : 2000
        case .scheduled:
            return region == .domestic ? 700 : 1600
        }
    }
}

enum CheckoutOffer: Sendable {
    case none
    case welcome
    case seasonal
    case credit

    func discount(subtotal: Int) -> Int {
        switch self {
        case .none:
            return 0
        case .welcome:
            return min(subtotal, 300)
        case .seasonal:
            return subtotal / 10
        case .credit:
            return min(subtotal, 1000)
        }
    }
}

struct CheckoutQuote: Equatable, Sendable {
    let subtotal: Int
    let discount: Int
    let shipping: Int
    let tax: Int

    var total: Int {
        subtotal - discount + shipping + tax
    }

    /// All amounts are in cents. Shipping eligibility uses the subtotal before discounts.
    init(
        cart: Cart,
        region: CheckoutRegion,
        delivery: DeliveryMethod,
        offer: CheckoutOffer,
        isMember: Bool
    ) {
        subtotal = cart.total
        let offerDiscount = offer.discount(subtotal: subtotal)
        let memberDiscount = isMember ? (subtotal - offerDiscount) / 20 : 0
        discount = offerDiscount + memberDiscount
        shipping = delivery.fee(subtotal: subtotal, region: region)
        tax = (subtotal - discount) * region.taxPercent / 100
    }
}
