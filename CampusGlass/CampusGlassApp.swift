import SwiftUI

@main
struct CampusGlassApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.light)
                .tint(Theme.accent)
        }
    }
}
