import SwiftUI

@main
struct AppMain: App {
    var body: some Scene {
        WindowGroup {
            let cart = Cart(prices: [300, 200])
            let quote = CheckoutQuote(
                cart: cart,
                region: .domestic,
                delivery: .standard,
                offer: .none,
                isMember: false
            )
            VStack {
                Text(cart.summary)
                Text("Checkout total: \(quote.total) cents")
            }
        }
    }
}
