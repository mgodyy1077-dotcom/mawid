import SwiftUI

@main
struct MawidApp: App {
    @StateObject private var store = EventStore.makeForLaunch()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active { store.refresh() }
        }
    }
}
