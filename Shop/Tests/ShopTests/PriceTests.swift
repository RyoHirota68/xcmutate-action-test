import Testing
import Shop

@Test func labels() {
    #expect(label(for: 250) == "premium")
    #expect(label(for: 20) == "standard")
}

@Test func membersGetTenPercentOff() {
    #expect(discounted(2000, member: true) == 1800)
}
