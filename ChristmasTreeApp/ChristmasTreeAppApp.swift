import SwiftUI

@main
struct ChristmasTreeAppApp: App {
    @StateObject private var store = TreeStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
