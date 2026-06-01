import SwiftData
import SwiftUI

@main
struct LifeTraceApp: App {
    @StateObject private var privacyLock = PrivacyLockManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(privacyLock)
        }
        .modelContainer(for: [
            RecordEntry.self,
            Habit.self,
            AppSettings.self
        ])
    }
}
