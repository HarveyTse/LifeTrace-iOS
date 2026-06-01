import SwiftUI
import CoreHaptics
import UIKit

enum DesignTokens {
    static let cornerRadius: CGFloat = 22
    static let largeCornerRadius: CGFloat = 30
    static let pagePadding: CGFloat = 20
    static let cardSpacing: CGFloat = 12
    static let settingsSectionSpacing: CGFloat = 24
    static let bottomEdgeFadeHeight: CGFloat = 110
    static let healthBlue = Color(red: 0.0, green: 0.48, blue: 1.0)

    static func color(named name: String) -> Color {
        switch name {
        case "blue": return .blue
        case "green": return .green
        case "mint": return .mint
        case "orange": return .orange
        case "pink": return .pink
        case "purple": return .purple
        case "teal": return .teal
        case "red": return .red
        case "indigo": return .indigo
        default: return .accentColor
        }
    }

    static func softColor(named name: String) -> Color {
        switch name {
        case "blue": return Color(red: 0.42, green: 0.68, blue: 0.92)
        case "green": return Color(red: 0.45, green: 0.76, blue: 0.58)
        case "mint": return Color(red: 0.52, green: 0.78, blue: 0.72)
        case "orange": return Color(red: 0.91, green: 0.62, blue: 0.36)
        case "pink": return Color(red: 0.86, green: 0.55, blue: 0.72)
        case "purple": return Color(red: 0.67, green: 0.55, blue: 0.86)
        case "teal": return Color(red: 0.38, green: 0.74, blue: 0.78)
        case "red": return Color(red: 0.88, green: 0.45, blue: 0.45)
        case "indigo": return Color(red: 0.49, green: 0.56, blue: 0.86)
        default: return .accentColor
        }
    }
}

enum AppTypography {
    // MARK: - 页面标题
    // 对应：今天页「今天」、记录页「全部记录」这类大标题。
    static let pageTitle = Font.system(size: AppTuning.typographyPageTitle, weight: .bold, design: .rounded)

    // MARK: - 顶部小标题与顶部文字操作按钮
    // 对应：滚动后顶部居中的「今天 / 全部记录」，以及底部弹出卡片顶部的「我的 / 编辑资料 / 管理卡片」等标题。
    static let topInlineTitle = Font.system(size: AppTuning.typographyTopInlineTitle, weight: .semibold)
    // 对应：选择 / 取消 / 完成 / 保存 / 全选 / 删除 这一类文字操作按钮。
    static let topActionButton = Font.system(size: AppTuning.typographyTopActionButton, weight: .semibold)
    // 对应：首页底部「编辑」小按钮。
    static let editButton = Font.system(size: AppTuning.typographyEditButton, weight: .semibold)

    // MARK: - 首页大板块
    // 对应：首页「记录一下 / 时间线」标题。
    static let sectionTitle = Font.system(size: AppTuning.typographySectionTitle, weight: .bold)
    // 对应：首页大板块标题左侧图标。
    static let sectionIcon = Font.system(size: AppTuning.typographySectionIcon, weight: .semibold)
    // 对应：首页和记录页「几条 / 共几条」这类小胶囊文字。
    static let capsuleText = Font.system(size: AppTuning.typographyCapsuleText, weight: .semibold)
    // 对应：首页记录一下右上角三点。
    static let ellipsisIcon = Font.system(size: AppTuning.typographyEllipsisIcon, weight: .semibold)

    // MARK: - 记录动作小卡片
    // 对应：阅读 / 健身 / 早睡 / 快速记录 这些卡片里的图标、标题、说明。
    static let actionTileIcon = Font.system(size: AppTuning.typographyActionTileIcon, weight: .bold)
    static let actionTileTitle = Font.system(size: AppTuning.typographyActionTileTitle, weight: .semibold)
    static let actionTileSubtitle = Font.system(size: AppTuning.typographyActionTileSubtitle, weight: .regular)

    // MARK: - 今天页时间线
    // 对应：今天页时间线条目的图标、标题和时间。
    static let timelineIcon = Font.system(size: AppTuning.typographyTimelineIcon, weight: .semibold)
    static let timelineTitle = Font.system(size: AppTuning.typographyTimelineTitle, weight: .medium)
    static let timelineTime = Font.system(size: AppTuning.typographyTimelineTime, weight: .regular)

    // MARK: - 设置类页面
    // 对应：我的页「隐私 / 记录 / 数据 / 关于」、编辑今天页「选项 / 排序」。
    static let settingsSectionTitle = Font.system(size: AppTuning.typographySettingsSectionTitle, weight: .semibold)
    // 对应：启用 Face ID / 记录位置 / 本地保存 / 时间线 / 记录一下。
    static let settingsRow = Font.system(size: AppTuning.typographySettingsRow, weight: .regular)
    // 对应：设置行左侧图标，以及同类设置项图标。
    static let settingsRowIcon = Font.system(size: AppTuning.typographySettingsRowIcon, weight: .medium)
    // 对应：设置说明小字，例如 Face ID、位置、本地保存等说明。
    static let settingsFootnote = Font.system(size: AppTuning.typographySettingsFootnote, weight: .regular)
    // 对应：我的页昵称。
    static let profileName = Font.system(size: AppTuning.typographyProfileName, weight: .semibold)

    // MARK: - 记录页列表
    // 对应：记录页日期分组标题。
    static let recordsDateTitle = Font.system(size: AppTuning.typographyRecordsDateTitle, weight: .semibold)
    // 对应：记录页列表主标题、备注、时间、左侧图标、右侧箭头、选择圆圈。
    static let recordsListTitle = Font.system(size: AppTuning.typographyRecordsListTitle, weight: .semibold)
    static let recordsListNote = Font.system(size: AppTuning.typographyRecordsListNote, weight: .regular)
    static let recordsListTime = Font.system(size: AppTuning.typographyRecordsListTime, weight: .regular)
    static let recordsListIcon = Font.system(size: AppTuning.typographyRecordsListIcon, weight: .semibold)
    static let recordsListChevron = Font.system(size: AppTuning.typographyRecordsListChevron, weight: .semibold)
    static let recordsSelectionCircle = Font.system(size: AppTuning.typographyRecordsSelectionCircle, weight: .semibold)
    // 对应：旧记录卡片标签。
    static let recordsTag = Font.system(size: AppTuning.typographyRecordsTag, weight: .semibold)
    // 对应：记录页空状态图标、标题、说明。
    static let emptyStateIcon = Font.system(size: AppTuning.typographyEmptyStateIcon, weight: .regular)
    static let emptyStateTitle = Font.system(size: AppTuning.typographyEmptyStateTitle, weight: .semibold)
    static let emptyStateSubtitle = Font.system(size: AppTuning.typographyEmptyStateSubtitle, weight: .regular)

    // MARK: - 弹出记录卡片
    // 对应：记录早睡 / 快速记录 这一类弹出卡片。
    static let composerIcon = Font.system(size: AppTuning.typographyComposerIcon, weight: .semibold)
    static let composerTitle = Font.system(size: AppTuning.typographyComposerTitle, weight: .semibold)
    static let composerSubtitle = Font.system(size: AppTuning.typographyComposerSubtitle, weight: .regular)
    static let composerPrimaryAction = Font.system(size: AppTuning.typographyComposerPrimaryAction, weight: .semibold)
    static let composerInput = Font.system(size: AppTuning.typographyComposerInput, weight: .regular)

    // MARK: - 记录详情
    // 对应：记录详情里的字段名、标题输入、正文输入、位置坐标和删除按钮。
    static let detailFieldLabel = Font.system(size: AppTuning.typographyDetailFieldLabel, weight: .regular)
    static let detailTitleInput = Font.system(size: AppTuning.typographyDetailTitleInput, weight: .medium)
    static let detailBodyInput = Font.system(size: AppTuning.typographyDetailBodyInput, weight: .regular)
    static let detailCoordinate = Font.system(size: AppTuning.typographyDetailCoordinate, weight: .regular)
    static let detailDeleteAction = Font.system(size: AppTuning.typographyDetailDeleteAction, weight: .regular)

    // MARK: - 兼容别名
    // 旧代码仍可使用这些名称，但实际归到上面的分类里，后续调参只改上面分类。
    static let settingsDoneButton = topActionButton
    static let sheetTitle = topInlineTitle
}

enum AppLocale {
    static var preferred: Locale {
        if let identifier = Locale.preferredLanguages.first {
            return Locale(identifier: identifier)
        }
        return .autoupdatingCurrent
    }
}

enum AppDateText {
    static func time(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_Hans_CN")
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

struct LiquidGlassCard: ViewModifier {
    let cornerRadius: CGFloat
    let tint: Color?

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .glassEffect(
                    .regular.tint(tint),
                    in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                )
        } else {
            content
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }
}

struct NativeSolidCard: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(cardColor, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    private var cardColor: Color {
        colorScheme == .dark ? Color(.secondarySystemGroupedBackground) : Color(.systemBackground)
    }
}

struct SheetGlassPanel: ViewModifier {
    let cornerRadius: CGFloat
    let tint: Color?

    func body(content: Content) -> some View {
        content
            .lifeCard(cornerRadius: cornerRadius, tint: tint)
    }
}

struct EditSheetGlassBackground: View {
    var body: some View {
        Rectangle()
            .fill(.clear)
            .modifier(EditSheetNativeGlass())
            .ignoresSafeArea()
    }
}

private struct EditSheetNativeGlass: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: Rectangle())
        } else {
            content.background(.regularMaterial)
        }
    }
}

extension View {
    func lifeCard(cornerRadius: CGFloat = DesignTokens.largeCornerRadius, tint: Color? = nil) -> some View {
        modifier(LiquidGlassCard(cornerRadius: cornerRadius, tint: tint))
    }

    func nativeSolidCard(cornerRadius: CGFloat = DesignTokens.largeCornerRadius) -> some View {
        modifier(NativeSolidCard(cornerRadius: cornerRadius))
    }

    func sheetGlassPanel(cornerRadius: CGFloat = 22, tint: Color? = .white.opacity(0.12)) -> some View {
        modifier(SheetGlassPanel(cornerRadius: cornerRadius, tint: tint))
    }

    @ViewBuilder
    func glassProminentIfAvailable() -> some View {
        if #available(iOS 26.0, *) {
            self.buttonStyle(.glassProminent)
        } else {
            self.buttonStyle(.bordered)
        }
    }

    @ViewBuilder
    func glassButtonIfAvailable() -> some View {
        if #available(iOS 26.0, *) {
            self.buttonStyle(.glass)
        } else {
            self.buttonStyle(.bordered)
        }
    }

    func glassIconControl(size: CGFloat = 52, tint: Color = .white.opacity(0.14)) -> some View {
        self
            .font(.headline.weight(.semibold))
            .foregroundStyle(.primary)
            .frame(width: size, height: size)
            .interactiveGlass(in: Circle(), tint: tint)
            .shadow(color: .black.opacity(0.055), radius: 18, x: 0, y: 10)
    }

    @ViewBuilder
    func adaptivePrimaryAction() -> some View {
        if #available(iOS 26.0, *) {
            self
                .buttonStyle(.bordered)
                .foregroundStyle(DesignTokens.healthBlue)
                .controlSize(.large)
        } else {
            self
                .buttonStyle(.bordered)
                .foregroundStyle(DesignTokens.healthBlue)
                .controlSize(.large)
        }
    }

    @ViewBuilder
    func elasticGlassControl() -> some View {
        if #available(iOS 26.0, *) {
            self.buttonStyle(.glass)
        } else {
            self.buttonStyle(.borderless)
        }
    }

    @ViewBuilder
    func interactiveGlass<S: Shape>(in shape: S, tint: Color? = nil) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.tint(tint).interactive(), in: shape)
        } else {
            self.background(.thinMaterial, in: shape)
        }
    }

    func floatingInteractiveGlass<S: Shape>(in shape: S, tint: Color? = .white.opacity(0.13)) -> some View {
        self
            .interactiveGlass(in: shape, tint: tint)
            .shadow(color: .black.opacity(0.075), radius: 22, x: 0, y: 12)
    }

    func cardDepthBackdrop(isActive: Bool) -> some View {
        self
            .blur(radius: isActive ? AppTuning.recordActionBackdropBlurRadius : 0)
            .scaleEffect(isActive ? AppTuning.recordActionBackdropScale : 1)
            .opacity(isActive ? AppTuning.recordActionBackdropOpacity : 1)
            .animation(.spring(response: 0.32, dampingFraction: 0.88), value: isActive)
    }

    func flatElasticCapsule(horizontalPadding: CGFloat = 12, minHeight: CGFloat = 32) -> some View {
        modifier(FlatElasticCapsule(horizontalPadding: horizontalPadding, minHeight: minHeight))
    }

    func flatCapsule(horizontalPadding: CGFloat = 12, minHeight: CGFloat = 32) -> some View {
        self
            .padding(.horizontal, horizontalPadding)
            .frame(minHeight: minHeight)
            .background(Color(.tertiarySystemFill), in: Capsule())
            .contentShape(Capsule())
    }

    func flatCapsuleButtonStyle(horizontalPadding: CGFloat = 12, minHeight: CGFloat = 32) -> some View {
        self.buttonStyle(FlatCapsuleButtonStyle(horizontalPadding: horizontalPadding, minHeight: minHeight))
    }

    @ViewBuilder
    func trackVerticalScrollOffset(_ offset: Binding<CGFloat>) -> some View {
        if #available(iOS 18.0, *) {
            self.onScrollGeometryChange(for: CGFloat.self) { geometry in
                max(geometry.contentOffset.y, 0)
            } action: { _, newValue in
                offset.wrappedValue = newValue
            }
        } else {
            self
        }
    }

    func softBounceHaptic() -> some View {
        modifier(SoftBounceHapticModifier())
    }

    func topBarCancelActionStyle() -> some View {
        self
            .selectionBarActionCarrier()
            .foregroundStyle(.primary)
    }

    func topBarConfirmActionStyle() -> some View {
        self
            .selectionBarActionCarrier()
            .foregroundStyle(DesignTokens.healthBlue)
    }

    func topBarDestructiveActionStyle() -> some View {
        self
            .selectionBarActionCarrier()
            .foregroundStyle(.red)
    }

    func selectionBarActionCarrier() -> some View {
        self
            .font(AppTypography.topActionButton)
            .frame(minWidth: 74, minHeight: 44)
            .contentShape(Capsule())
            .floatingInteractiveGlass(in: Capsule(), tint: .white.opacity(0.13))
    }

    func selectionBarCancelActionStyle() -> some View {
        self
            .selectionBarActionCarrier()
            .foregroundStyle(.primary)
    }

    func selectionBarDestructiveActionStyle() -> some View {
        self
            .selectionBarActionCarrier()
            .foregroundStyle(.red)
    }
}

private struct FlatElasticCapsule: ViewModifier {
    @GestureState private var dragTranslation: CGSize = .zero

    let horizontalPadding: CGFloat
    let minHeight: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, horizontalPadding)
            .frame(minHeight: minHeight)
            .background(Color(.tertiarySystemFill), in: Capsule())
            .contentShape(Capsule())
            .scaleEffect(x: scaleX, y: scaleY)
            .animation(.spring(response: 0.24, dampingFraction: 0.74), value: dragTranslation)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .updating($dragTranslation) { value, state, _ in
                        state = value.translation
                    }
            )
    }

    private var pull: CGFloat {
        min(hypot(dragTranslation.width, dragTranslation.height) / 90, 1)
    }

    private var scaleX: CGFloat {
        1 + pull * 0.035
    }

    private var scaleY: CGFloat {
        1 - pull * 0.025
    }
}

private struct FlatCapsuleButtonStyle: ButtonStyle {
    let horizontalPadding: CGFloat
    let minHeight: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, horizontalPadding)
            .frame(minHeight: minHeight)
            .background(Color(.tertiarySystemFill), in: Capsule())
            .contentShape(Capsule())
            .scaleEffect(x: configuration.isPressed ? 1.025 : 1, y: configuration.isPressed ? 0.976 : 1)
            .animation(.spring(response: 0.22, dampingFraction: 0.76), value: configuration.isPressed)
    }
}

private struct ScrollBounceState: Equatable {
    let offsetY: CGFloat
    let maxOffsetY: CGFloat
    let containerHeight: CGFloat
}

private struct SoftBounceHapticModifier: ViewModifier {
    @StateObject private var haptics = ScrollResistanceHaptics()

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(for: ScrollBounceState.self) { geometry in
                ScrollBounceState(
                    offsetY: geometry.contentOffset.y,
                    maxOffsetY: max(geometry.contentSize.height - geometry.containerSize.height, 0),
                    containerHeight: geometry.containerSize.height
                )
            } action: { _, state in
                handle(state)
            }
        } else {
            content
        }
    }

    private func handle(_ state: ScrollBounceState) {
        let topOverscroll = max(-state.offsetY, 0)

        guard topOverscroll > 1 else {
            haptics.stop()
            return
        }

        let maxResistanceDistance = max(state.containerHeight * 0.5, 120)
        let normalized = min(topOverscroll / maxResistanceDistance, 1)
        let nonlinearProgress = pow(normalized, 1.25)
        haptics.update(progress: nonlinearProgress)
    }
}

@MainActor
private final class ScrollResistanceHaptics: ObservableObject {
    private var engine: CHHapticEngine?
    private var player: CHHapticAdvancedPatternPlayer?
    private var isPlaying = false

    func update(progress: CGFloat) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }

        do {
            try ensurePlayer()
            if !isPlaying {
                try player?.start(atTime: CHHapticTimeImmediate)
                isPlaying = true
            }

            let clamped = min(max(progress, 0), 1)
            let intensity = Float(0.22 + clamped * 0.78)
            let sharpness = Float(0.12 + clamped * 0.24)
            try player?.sendParameters(
                [
                    CHHapticDynamicParameter(parameterID: .hapticIntensityControl, value: intensity, relativeTime: 0),
                    CHHapticDynamicParameter(parameterID: .hapticSharpnessControl, value: sharpness, relativeTime: 0)
                ],
                atTime: CHHapticTimeImmediate
            )
        } catch {
            stop()
        }
    }

    func stop() {
        guard isPlaying else { return }

        do {
            try player?.sendParameters(
                [
                    CHHapticDynamicParameter(parameterID: .hapticIntensityControl, value: 0, relativeTime: 0),
                    CHHapticDynamicParameter(parameterID: .hapticSharpnessControl, value: 0, relativeTime: 0)
                ],
                atTime: 0
            )
            try player?.stop(atTime: CHHapticTimeImmediate)
        } catch {}

        isPlaying = false
    }

    private func ensurePlayer() throws {
        if engine == nil {
            let newEngine = try CHHapticEngine()
            newEngine.stoppedHandler = { [weak self] _ in
                Task { @MainActor in
                    self?.isPlaying = false
                    self?.player = nil
                }
            }
            engine = newEngine
        }

        try engine?.start()

        if player == nil {
            let event = CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.18)
                ],
                relativeTime: 0,
                duration: 20
            )
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            player = try engine?.makeAdvancedPlayer(with: pattern)
        }
    }
}

struct AppLiquidBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        (colorScheme == .dark ? Color.black : Color(.systemGroupedBackground))
        .ignoresSafeArea()
    }
}

struct SystemEdgeFade: View {
    @Environment(\.colorScheme) private var colorScheme

    enum Edge {
        case top
        case bottom
    }

    let edge: Edge
    let height: CGFloat

    var body: some View {
        fadeGradient
            .frame(height: height)
            .allowsHitTesting(false)
    }

    private var baseColor: Color {
        colorScheme == .dark ? .black : Color(.systemGroupedBackground)
    }

    private var fadeGradient: LinearGradient {
        switch edge {
        case .top:
            LinearGradient(
                stops: stops(for: .top),
                startPoint: .top,
                endPoint: .bottom
            )
        case .bottom:
            LinearGradient(
                stops: stops(for: .bottom),
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private func stops(for edge: Edge) -> [Gradient.Stop] {
        let bottomStops: [(opacity: Double, location: CGFloat)] = [
            (0, 0),
            (0.52, 0.28),
            (0.92, 0.62),
            (1, 1)
        ]

        let stops = edge == .bottom
            ? bottomStops
            : bottomStops.reversed().map { ($0.opacity, 1 - $0.location) }

        return stops.map { stop in
            .init(color: baseColor.opacity(stop.opacity), location: stop.location)
        }
    }
}
