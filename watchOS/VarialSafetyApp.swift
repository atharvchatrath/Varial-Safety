import SwiftUI

@main
struct VarialSafetyApp: App {
    init() {
        // Initialize WatchConnectivity session on app launch
        WatchSessionManager.shared.startSession()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
