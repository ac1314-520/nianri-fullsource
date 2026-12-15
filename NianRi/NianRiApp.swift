import SwiftUI

@main
struct NianRiApp: App {
    @StateObject private var store = NianRiStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .tint(Color.nrAccent)
        }
    }
}
