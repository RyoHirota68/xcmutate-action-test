@testable import Bench

func order(
    status: OrderStatus = .placed,
    payment: PaymentMethod = .card,
    lines: [OrderLine] = [OrderLine(sku: "TEA", quantity: 1, giftWrapped: false)],
    country: String = "JP",
    business: Bool = false,
    coupon: String? = nil
) -> Order {
    Order(id: "T-1", status: status, payment: payment, lines: lines, country: country, isBusinessCustomer: business, couponCode: coupon)
}

func account(
    name: String = "Aki",
    email: String = "aki@example.com",
    role: Role = .editor,
    verified: Bool = true,
    suspended: Bool = false
) -> Account {
    Account(name: name, email: email, role: role, verified: verified, suspended: suspended)
}
