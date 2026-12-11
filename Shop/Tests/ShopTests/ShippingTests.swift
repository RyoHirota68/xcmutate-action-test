import Testing
import Shop

// No case has a coupon without a membership, so dropping the coupon goes unnoticed.
@Test func freeShipping() {
    #expect(hasFreeShipping(isMember: true, hasCoupon: false))
    #expect(!hasFreeShipping(isMember: false, hasCoupon: false))
}
