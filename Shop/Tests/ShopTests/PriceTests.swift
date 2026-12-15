import Testing
import Shop

@Test func labels() {
    #expect(label(for: 250) == "premium")
    #expect(label(for: 20) == "standard")
}

@Test func priceAtTheThresholdIsNotExpensive() {
    #expect(!isExpensive(100))
}
