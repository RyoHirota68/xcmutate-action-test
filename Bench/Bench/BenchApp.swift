import SwiftUI

@main
struct BenchApp: App {
    var body: some Scene {
        WindowGroup {
            Text(OrderSummary(order: .sample).headline)
        }
    }
}
