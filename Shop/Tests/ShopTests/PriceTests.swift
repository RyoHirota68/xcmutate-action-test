import Testing
import Shop

@Test func labels() {
    #expect(label(for: 250) == "premium")
    #expect(label(for: 20) == "standard")
}

// Calls shipsFree(_:isMember:) and checks nothing about its result
@Test func shippingRuns() {
    _ = shipsFree(80, isMember: false)
}
