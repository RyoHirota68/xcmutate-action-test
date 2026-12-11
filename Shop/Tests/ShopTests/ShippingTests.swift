import Testing
import Shop

@Test func shippingIsFreeFromFifty() {
    #expect(shippingFee(for: 50, isMember: false) == 0)
    #expect(shippingFee(for: 49, isMember: false) == 5)
}

@Test func membersShipForFree() {
    #expect(shippingFee(for: 10, isMember: true) == 0)
}

@Test func totalIncludesShipping() {
    #expect(totalWithShipping(20, isMember: false) == 25)
    #expect(totalWithShipping(20, isMember: true) == 20)
}
