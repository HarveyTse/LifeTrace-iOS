import SwiftData
import SwiftUI

struct QuickCheckInPanelView: View {
    @Query private var settings: [AppSettings]
    let habits: [Habit]
    let onHabitTapped: (Habit) -> Void
    let onQuickRecordTapped: () -> Void
    let onPanelSheetOpened: () -> Void
    let onPanelSheetDismissed: () -> Void
    @State private var activeSheet: CardSheet?
    @State private var isShowingHapticSamples = false

    private var appSettings: AppSettings? {
        settings.first
    }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        HomeSectionCard(title: "记录一下", systemImage: "checkmark.seal.fill") {
            Menu {
                Button {
                    AppHaptics.lightOpenSurface()
                    onPanelSheetOpened()
                    activeSheet = .add
                } label: {
                    Label("添加卡片", systemImage: "plus")
                }
                Button {
                    AppHaptics.lightOpenSurface()
                    onPanelSheetOpened()
                    activeSheet = .manage
                } label: {
                    Label("管理卡片", systemImage: "square.grid.2x2")
                }
                Button {
                    AppHaptics.lightOpenSurface()
                    onPanelSheetOpened()
                    isShowingHapticSamples = true
                } label: {
                    Label("震动样本", systemImage: "waveform.path.ecg")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(AppTypography.ellipsisIcon)
                    .foregroundStyle(.secondary)
                    .frame(width: 20, height: 20)
                    .flatElasticCapsule(horizontalPadding: 12, minHeight: 32)
            }
            .buttonStyle(.plain)
            .tint(.secondary)
            .accessibilityLabel("管理记录卡片")
        } content: {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(habits) { habit in
                    Button {
                        onHabitTapped(habit)
                    } label: {
                        habitTile(habit)
                    }
                    .buttonStyle(.plain)
                    .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .clipped()
                }

                if appSettings?.quickRecordVisible ?? true {
                    Button(action: onQuickRecordTapped) {
                        quickRecordTile
                    }
                    .buttonStyle(.plain)
                    .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .clipped()
                }
            }
        }
        .sheet(item: $activeSheet, onDismiss: {
            onPanelSheetDismissed()
            AppHaptics.dismissSurface()
        }) { sheet in
            switch sheet {
            case .add:
                AddRecordCardView()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.hidden)
                    .presentationBackground {
                        EditSheetGlassBackground()
                    }
            case .manage:
                ManageRecordCardsView()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.hidden)
                    .presentationBackground {
                        EditSheetGlassBackground()
                    }
            }
        }
        .sheet(isPresented: $isShowingHapticSamples, onDismiss: {
            onPanelSheetDismissed()
        }) {
            HapticLabPanel()
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .presentationBackground {
                    EditSheetGlassBackground()
                }
        }
    }

    private func habitTile(_ habit: Habit) -> some View {
        let color = DesignTokens.softColor(named: habit.colorName)
        return RecordActionTile(
            title: habit.name,
            subtitle: subtitle(for: habit),
            systemImage: habit.iconName,
            color: color,
            tint: color.opacity(0.16)
        )
    }

    private var quickRecordTile: some View {
        RecordActionTile(
            title: "快速记录",
            subtitle: "补一件刚发生的事",
            systemImage: "square.and.pencil",
            color: .primary,
            tint: Color.primary.opacity(0.1)
        )
    }

    private func subtitle(for habit: Habit) -> String {
        if let subtitle = habit.subtitle?.trimmingCharacters(in: .whitespacesAndNewlines), !subtitle.isEmpty {
            return subtitle
        }

        switch habit.name {
        case "阅读":
            return "把这一页读完"
        case "健身":
            return "完成今天这组"
        case "早睡":
            return "给明天留点力气"
        default:
            return "记录这一次"
        }
    }

}

private struct RecordActionTile: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let color: Color
    let tint: Color

    private let titleLeadingOffset: CGFloat = 3

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: systemImage)
                .font(AppTypography.actionTileIcon)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.14), in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(AppTypography.actionTileTitle)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                Text(subtitle)
                    .font(AppTypography.actionTileSubtitle)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, titleLeadingOffset)
        }
        .frame(maxWidth: .infinity, minHeight: 92, alignment: .topLeading)
        .padding(EdgeInsets(top: 16, leading: 16, bottom: 18, trailing: 14))
        .nativeSolidCard(cornerRadius: 22)
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(tint)
                .allowsHitTesting(false)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            .black.opacity(AppTuning.homeSectionDarkSideLightingOpacity),
                            .clear,
                            .white.opacity(AppTuning.homeSectionLightSideLightingOpacity)
                        ],
                        startPoint: .bottomLeading,
                        endPoint: .topTrailing
                    )
                )
                .allowsHitTesting(false)
        }
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private enum CardSheet: Identifiable {
    case add
    case manage

    var id: String {
        switch self {
        case .add: return "add"
        case .manage: return "manage"
        }
    }
}
