import SwiftUI

@main
struct BloomApp: App {
    @State private var store = CycleStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            Group {
                if store.settings.faceIDEnabled && !store.isUnlocked {
                    AppLockGateView()
                } else {
                    RootTabView()
                }
            }
            .environment(store)
            .preferredColorScheme(store.settings.isDarkMode ? .dark : .light)
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .background && store.settings.faceIDEnabled {
                    store.isUnlocked = false
                    store.lastAuthError = nil
                }
            }
        }
    }
}
