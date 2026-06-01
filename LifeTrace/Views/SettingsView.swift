import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var settings: [AppSettings]
    @Query private var entries: [RecordEntry]
    @Query private var habits: [Habit]
    @EnvironmentObject private var privacyLock: PrivacyLockManager

    @State private var isShowingClearConfirmation = false

    private var appSettings: AppSettings? {
        settings.first
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("启用 Face ID", isOn: Binding(
                        get: { appSettings?.privacyLockEnabled ?? false },
                        set: { newValue in
                            appSettings?.privacyLockEnabled = newValue
                            appSettings?.updatedAt = .now
                            if !newValue { privacyLock.lock() }
                        }
                    ))
                } header: {
                    Text("安全")
                } footer: {
                    Text("所有数据仅保存在本机。启用后，进入 App 时需要 Face ID 或设备密码。")
                }

                Section("管理") {
                    NavigationLink("记录卡片") {
                        HabitManagementView()
                    }
                }

                Section {
                    Button("清空全部记录", role: .destructive) {
                        isShowingClearConfirmation = true
                    }
                } header: {
                    Text("数据")
                } footer: {
                    Text("第一版不做云同步、不做账号、不上传任何数据。")
                }

                Section("关于") {
                    LabeledContent("App", value: "日迹")
                    LabeledContent("版本", value: "1.0")
                    LabeledContent("定位", value: "全生活时间线记录")
                }
            }
            .navigationTitle("设置")
            .alert("确认清空全部记录？", isPresented: $isShowingClearConfirmation) {
                Button("取消", role: .cancel) {}
                Button("清空", role: .destructive) {
                    entries.forEach { modelContext.delete($0) }
                }
            } message: {
                Text("只删除已经创建的事件记录，这将无法恢复。")
            }
        }
    }
}
