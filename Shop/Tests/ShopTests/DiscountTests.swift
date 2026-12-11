import Testing
import Shop

@Test func noDiscountBelowTenItems() {
    #expect(discountedTotal(price: 100, quantity: 9) == 900)
    #expect(discountedTotal(price: 7, quantity: 3) == 21)
}

@Test func discountFromTenItems() {
    #expect(discountedTotal(price: 100, quantity: 10) == 900)
    #expect(discountedTotal(price: 50, quantity: 20) == 900)
}
