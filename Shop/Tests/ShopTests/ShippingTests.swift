import Testing
import Shop

// Checks values far from the threshold only: nothing tells `>` from `>=`.
@Test func freeShipping() {
    #expect(shipsFree(total: 120))
    #expect(!shipsFree(total: 10))
}
