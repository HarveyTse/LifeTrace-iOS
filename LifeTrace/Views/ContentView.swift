import SwiftData
import SwiftUI
import UIKit

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var privacyLock: PrivacyLockManager
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    @Query private var settings: [AppSettings]
    @State private var selectedTab: AppTab = AppTab.initial
    @State private var inactiveAt: Date?
    @State private var tabLandingHapticTask: Task<Void, Never>?

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("今天", systemImage: "square.grid.2x2.fill")
                }
                .tag(AppTab.today)

            AllRecordsView()
                .tabItem {
                    Label("记录", systemImage: "doc.text")
                }
                .tag(AppTab.records)
        }
        .tint(DesignTokens.healthBlue)
        .fullScreenCover(isPresented: lockGateBinding) {
            AppLockGateView()
        }
        .task {
            SeedData.ensureDefaults(
                modelContext: modelContext,
                habits: habits,
                settings: settings
            )
        }
        .onChange(of: selectedTab) { oldTab, newTab in
            guard oldTab != newTab else { return }
            tabLandingHapticTask?.cancel()
            tabLandingHapticTask = Task {
                try? await Task.sleep(for: .milliseconds(AppTuning.tabLandingHapticDelayMilliseconds))
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    playTabLandingHaptic()
                }
            }
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            guard let appSettings = settings.first, appSettings.privacyLockEnabled else { return }
            guard !privacyLock.isAuthenticating else { return }

            if newPhase != .active {
                inactiveAt = .now
                if appSettings.lockTimeout == .immediately {
                    privacyLock.lock()
                }
            } else if oldPhase != .active {
                if privacyLock.isUnlocked {
                    inactiveAt = nil
                    return
                }
                let elapsed = inactiveAt.map { Date.now.timeIntervalSince($0) } ?? .infinity
                if elapsed >= appSettings.lockTimeout.interval {
                    privacyLock.lock()
                }
            }
        }
    }

    private var lockGateBinding: Binding<Bool> {
        Binding(
            get: {
                settings.first?.privacyLockEnabled == true && !privacyLock.isUnlocked
            },
            set: { _ in }
        )
    }

    private func playTabLandingHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.prepare()
        generator.impactOccurred(intensity: AppTuning.tabLandingHapticIntensity)
    }
}

private enum AppTab: Hashable {
    case today
    case records

    static var initial: AppTab {
        ProcessInfo.processInfo.arguments.contains("--records-tab") ? .records : .today
    }
}

private struct AppLockGateView: View {
    @EnvironmentObject private var privacyLock: PrivacyLockManager

    var body: some View {
        ZStack {
            AppLiquidBackground()
            VStack(spacing: 18) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 28, weight: .bold))
                    .frame(width: 72, height: 72)
                    .interactiveGlass(in: Circle(), tint: .white.opacity(0.12))

                VStack(spacing: 6) {
                    Text("日迹已锁定")
                        .font(.title2.weight(.bold))
                    Text("使用 Face ID 或设备密码继续")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Button {
                    Task { await privacyLock.unlock() }
                } label: {
                    Text("解锁")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .adaptivePrimaryAction()
                .padding(.top, 8)
            }
            .padding(24)
            .frame(maxWidth: 320)
            .lifeCard(tint: .white.opacity(0.18))
        }
        .task {
            await privacyLock.unlock()
        }
        .interactiveDismissDisabled()
    }
}
