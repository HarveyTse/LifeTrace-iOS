import SwiftData
import SwiftUI

struct LockBannerView: View {
    @EnvironmentObject private var privacyLock: PrivacyLockManager

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: privacyLock.isUnlocked ? "lock.open.fill" : "lock.fill")
                .foregroundStyle(privacyLock.isUnlocked ? .green : .secondary)
                .frame(width: 32, height: 32)
                .interactiveGlass(in: Circle(), tint: .white.opacity(0.08))

            VStack(alignment: .leading, spacing: 3) {
                Text(privacyLock.isUnlocked ? "App 已解锁" : "App 已锁定")
                    .font(.subheadline.weight(.semibold))
                Text(privacyLock.isUnlocked ? "离开前可手动锁定。" : "用 Face ID 或设备密码继续。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button(privacyLock.isUnlocked ? "锁定" : "解锁") {
                if privacyLock.isUnlocked {
                    privacyLock.lock()
                } else {
                    Task { await privacyLock.unlock() }
                }
            }
            .glassProminentIfAvailable()
            .controlSize(.small)
        }
        .padding(14)
        .lifeCard(cornerRadius: 22, tint: .blue.opacity(0.12))
        .alert("解锁失败", isPresented: Binding(
            get: { privacyLock.authError != nil },
            set: { if !$0 { privacyLock.authError = nil } }
        )) {
            Button("知道了", role: .cancel) { privacyLock.authError = nil }
        } message: {
            Text(privacyLock.authError ?? "")
        }
    }
}
