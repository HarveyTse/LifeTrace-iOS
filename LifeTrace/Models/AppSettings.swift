import Foundation
import SwiftData

@Model
final class AppSettings {
    @Attribute(.unique) var id: UUID
    var privacyLockEnabled: Bool
    var lockTimeoutRawValue: String
    var recordsLocationEnabled: Bool
    var quickRecordVisible: Bool
    var nickname: String
    var avatarImageData: Data?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        privacyLockEnabled: Bool = false,
        lockTimeout: LockTimeout = .oneMinute,
        recordsLocationEnabled: Bool = false,
        quickRecordVisible: Bool = true,
        nickname: String = "Harvey",
        avatarImageData: Data? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.privacyLockEnabled = privacyLockEnabled
        self.lockTimeoutRawValue = lockTimeout.rawValue
        self.recordsLocationEnabled = recordsLocationEnabled
        self.quickRecordVisible = quickRecordVisible
        self.nickname = nickname
        self.avatarImageData = avatarImageData
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var lockTimeout: LockTimeout {
        get { LockTimeout(rawValue: lockTimeoutRawValue) ?? .oneMinute }
        set { lockTimeoutRawValue = newValue.rawValue }
    }
}

enum LockTimeout: String, CaseIterable, Identifiable {
    case immediately
    case oneMinute
    case fiveMinutes

    var id: String { rawValue }

    var title: String {
        switch self {
        case .immediately: return "立即"
        case .oneMinute: return "1 分钟"
        case .fiveMinutes: return "5 分钟"
        }
    }

    var interval: TimeInterval {
        switch self {
        case .immediately: return 0
        case .oneMinute: return 60
        case .fiveMinutes: return 300
        }
    }
}
