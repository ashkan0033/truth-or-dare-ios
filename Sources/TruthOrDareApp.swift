import SwiftUI

@main
struct TruthOrDareApp: App {
    @StateObject private var store = GameStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(store)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }
}
