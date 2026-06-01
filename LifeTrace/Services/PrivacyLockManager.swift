import Foundation
import LocalAuthentication

@MainActor
final class PrivacyLockManager: ObservableObject {
    @Published var isUnlocked = false
    @Published var isAuthenticating = false
    @Published var authError: String?

    func lock() {
        guard !isAuthenticating else { return }
        isUnlocked = false
    }

    func unlock() async {
        guard !isUnlocked, !isAuthenticating else { return }
        isAuthenticating = true
        defer { isAuthenticating = false }

        let context = LAContext()
        context.localizedFallbackTitle = "使用密码"
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            await evaluate(context, policy: .deviceOwnerAuthenticationWithBiometrics)
            if isUnlocked { return }
        }

        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            authError = "这台设备还没有可用的 Face ID 或设备密码。"
            return
        }

        await evaluate(context, policy: .deviceOwnerAuthentication)
    }

    private func evaluate(_ context: LAContext, policy: LAPolicy) async {
        authError = nil

        do {
            let success = try await context.evaluatePolicy(
                policy,
                localizedReason: "解锁日迹"
            )
            isUnlocked = success
            authError = success ? nil : "未能完成解锁。"
        } catch {
            authError = "未能完成解锁：\(error.localizedDescription)"
        }
    }
}
