import SwiftData
import SwiftUI

struct HabitManagementView: View {
    var body: some View {
        ManageRecordCardsView()
    }
}

struct AddRecordCardView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var name = ""
    @State private var subtitle = ""
    @State private var iconName = CardPickerData.icons[0]
    @State private var colorName = CardPickerData.colors[0].id

    private let subtitleLimit = 8

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("添加卡片")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .padding(.top, 8)

                    VStack(alignment: .leading, spacing: 14) {
                        fieldTitle("名称")
                        TextField("例如：喝水", text: $name)
                            .textFieldStyle(.roundedBorder)

                        fieldTitle("短文案（最多 8 个字）")
                        TextField("例如：补足这一杯", text: $subtitle)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: subtitle) { _, newValue in
                                if newValue.count > subtitleLimit {
                                    subtitle = String(newValue.prefix(subtitleLimit))
                                }
                            }
                    }
                    .padding(18)
                    .lifeCard(tint: .white.opacity(0.12))

                    VStack(alignment: .leading, spacing: 14) {
                        fieldTitle("图标")
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5), spacing: 10) {
                            ForEach(CardPickerData.icons, id: \.self) { icon in
                                Button {
                                    iconName = icon
                                } label: {
                                    Image(systemName: icon)
                                        .font(.title3.weight(.semibold))
                                        .foregroundStyle(iconName == icon ? DesignTokens.healthBlue : .primary)
                                        .frame(width: 48, height: 48)
                                        .interactiveGlass(
                                            in: Circle(),
                                            tint: iconName == icon ? DesignTokens.healthBlue.opacity(0.18) : .white.opacity(0.08)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(18)
                    .lifeCard(tint: .white.opacity(0.12))

                    VStack(alignment: .leading, spacing: 14) {
                        fieldTitle("颜色")
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                            ForEach(CardPickerData.colors) { color in
                                Button {
                                    colorName = color.id
                                } label: {
                                    HStack(spacing: 8) {
                                        Circle()
                                            .fill(DesignTokens.softColor(named: color.id))
                                            .frame(width: 18, height: 18)
                                        Text(color.name)
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(.primary)
                                        Spacer(minLength: 0)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 10)
                                    .interactiveGlass(
                                        in: RoundedRectangle(cornerRadius: 14, style: .continuous),
                                        tint: colorName == color.id ? DesignTokens.softColor(named: color.id).opacity(0.2) : .white.opacity(0.06)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(18)
                    .lifeCard(tint: .white.opacity(0.12))

                    Button {
                        addCard()
                    } label: {
                        Text("添加卡片")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .adaptivePrimaryAction()
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .padding(.top, 4)
                }
                .padding(DesignTokens.pagePadding)
                .padding(.bottom, 24)
            }
            .background(Color.clear)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Text("取消")
                            .topBarCancelActionStyle()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func fieldTitle(_ title: String) -> some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
    }

    private func addCard() {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { return }

        modelContext.insert(Habit(
            name: cleanName,
            iconName: iconName,
            colorName: colorName,
            subtitle: subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        ))
        dismiss()
    }
}

struct ManageRecordCardsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    @Query private var settings: [AppSettings]

    private var appSettings: AppSettings? { settings.first }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("显示快速记录", isOn: Binding(
                        get: { appSettings?.quickRecordVisible ?? true },
                        set: { newValue in
                            appSettings?.quickRecordVisible = newValue
                            appSettings?.updatedAt = .now
                        }
                    ))
                    .tint(.green)
                }

                Section("当前卡片") {
                    ForEach(habits) { habit in
                        HStack(spacing: 12) {
                            Image(systemName: habit.iconName)
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(DesignTokens.softColor(named: habit.colorName))
                                .frame(width: 36, height: 36)
                                .background(DesignTokens.softColor(named: habit.colorName).opacity(0.16), in: Circle())

                            VStack(alignment: .leading, spacing: 3) {
                                Text(habit.name)
                                    .font(.body.weight(.semibold))
                                if let subtitle = habit.subtitle, !subtitle.isEmpty {
                                    Text(subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                modelContext.delete(habit)
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.clear)
            .navigationTitle("管理卡片")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private enum CardPickerData {
    static let icons = [
        "checkmark.circle.fill",
        "book.fill",
        "figure.strengthtraining.traditional",
        "figure.run",
        "figure.walk",
        "moon.zzz.fill",
        "sun.max.fill",
        "drop.fill",
        "cup.and.saucer.fill",
        "fork.knife",
        "heart.fill",
        "brain.head.profile",
        "pencil.and.outline",
        "sparkles",
        "leaf.fill",
        "bed.double.fill",
        "music.note",
        "camera.fill",
        "message.fill",
        "star.fill"
    ]

    static let colors: [CardColor] = [
        CardColor(id: "blue", name: "雾蓝"),
        CardColor(id: "green", name: "草木绿"),
        CardColor(id: "mint", name: "薄荷"),
        CardColor(id: "teal", name: "湖水"),
        CardColor(id: "purple", name: "淡紫"),
        CardColor(id: "pink", name: "豆沙粉"),
        CardColor(id: "orange", name: "暖橙"),
        CardColor(id: "red", name: "柔红"),
        CardColor(id: "indigo", name: "靛蓝")
    ]
}

private struct CardColor: Identifiable {
    let id: String
    let name: String
}
