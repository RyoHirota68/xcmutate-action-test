import Testing
import Shop

@Test func shippingFees() {
    #expect(shippingFee(for: 80) == 0)
    #expect(shippingFee(for: 10) == 5)
}
