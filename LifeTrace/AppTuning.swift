import Foundation
import UIKit

enum AppTuning {
    // 类型：小标题出现确认。
    // 适用：顶部中间小标题「今天」从隐藏变为可见时的一下柔和触感。
    // 范围大致是 0.0 到 1.0；越大越明显，越小越轻。
    // 当前 0.48：柔和但能感知，适合“小标题出现”的轻确认。
    static let collapsedTitleHapticIntensity: Double = 0.48

    // 类型：底部导航落位确认。
    // 适用：底部导航切换后，选中液态玻璃落位时的一下柔和触感。
    // 范围大致是 0.0 到 1.0；越大落地感越明显，越小越克制。
    // 当前 0.44：比小标题更轻一点，避免频繁切换时打扰。
    static let tabLandingHapticIntensity: Double = 0.44

    // 类型：底部导航落位时机。
    // 适用：底部导航切换后，延迟多少毫秒再触发上面的落位触感。
    // 1000 毫秒 = 1 秒。建议在 100 到 220 之间调。
    // 数字越小越早震，越大越晚震；当前 120ms 是 Harvey 当前调试值。
    static let tabLandingHapticDelayMilliseconds: Int64 = 120

    // 类型：主打开类 / 主要表面唤起。
    // 适用：点击头像打开「我的」、点击编辑、记录动作卡片、快速记录、编辑资料等主要卡片/表面。
    // 范围大致是 0.0 到 1.0；越大越明显，越小越轻。
    // 当前 0.55：使用 5 号 soft，作为“点击打开/唤起”的统一手感。
    static let openSurfaceHapticIntensity: Double = 0.55

    // 类型：弱打开类 / 轻入口确认。
    // 适用：三个点菜单里的添加/管理、记录详情、选择、删除、清空全部记录等较轻入口。
    // 范围大致是 0.0 到 1.0；越大越明显，越小越轻。
    // 当前 0.35：比主要打开类更克制，适合轻量入口。
    static let lightOpenSurfaceHapticIntensity: Double = 0.35

    // 类型：卡片收回类 / 表面关闭落点。
    // 适用：「我的」、编辑今天、快速记录、记录动作填写、添加/管理卡片、编辑资料等 sheet 收回。
    // 不适用：记录详情收回、三点菜单收回、删除确认 popover 收回。
    // 范围大致是 0.0 到 1.0；越大越明显，越小越轻。
    // 当前 0.38：比打开动作更柔软一点，适合“收回/关闭”的轻落点。
    static let dismissSurfaceHapticIntensity: Double = 0.38

    // 类型：背景层级分离测试。
    // 适用：点击记录动作卡片后，填写卡片弹出时，今天页背景轻微变远。
    // 范围建议：模糊 0 到 10；数字越大越糊。当前 4 是克制测试值。
    static let recordActionBackdropBlurRadius: Double = 6

    // 类型：背景层级分离测试。
    // 适用：同上，背景轻微缩小来制造“离远一点”的层级感。
    // 范围建议：0.97 到 1.0；越小背景退得越明显。当前 0.985 是很轻的退后。
    static let recordActionBackdropScale: Double = 1

    // 类型：背景层级分离测试。
    // 适用：同上，背景轻微降低存在感，但不能影响辨认。
    // 范围建议：0.85 到 1.0；越小背景越淡。当前 0.94 是轻微降低。
    static let recordActionBackdropOpacity: Double = 0.6

    // 类型：今天页大玻璃深色底色。
    // 适用：今天页「记录一下」「时间线」这类大板块，在深色模式下的底色强度。
    // 范围建议：0.03 到 0.14；越大越亮灰，越小越接近黑色背景。
    // 当前 0.075：比之前 0.18 暗很多，避免深色模式像高对比灰块。
    static let homeSectionCardDarkTintOpacity: Double = 0.06

    // 类型：今天页大玻璃浅色底色。
    // 适用：同上，但只影响浅色模式。
    // 范围建议：0.25 到 0.45；越大玻璃底越明显。
    // 当前 0.38：保留之前浅色模式比较清爽的效果。
    static let homeSectionCardLightTintOpacity: Double = 0.40

    // 类型：全局玻璃深色 tint 衰减。
    // 适用：所有 lifeCard 传入 tint 后，在深色模式下再乘一次这个比例。
    // 范围建议：0.20 到 0.60；越小越暗，越大越接近传入颜色。
    // 当前 0.36：用于压低深色模式的亮灰感。
    static let glassDarkTintMultiplier: Double = 0.20

    // 类型：全局玻璃深色描边高光。
    // 适用：lifeCard 外圈渐变描边的三个亮度点，只影响深色模式。
    // 范围建议：0.0 到 0.16；越大白边越明显。
    // 当前值尽量弱，避免出现一圈明显白线。
    static let glassDarkHighlightStartOpacity: Double = 0.065
    static let glassDarkHighlightMiddleOpacity: Double = 0.010
    static let glassDarkHighlightEndOpacity: Double = 0.02

    // 类型：全局玻璃浅色描边高光。
    // 适用：lifeCard 外圈渐变描边的三个亮度点，只影响浅色模式。
    // 范围建议：0.0 到 0.50；越大玻璃边缘越亮。
    // 当前值沿用之前浅色模式效果。
    static let glassLightHighlightStartOpacity: Double = 0.42
    static let glassLightHighlightMiddleOpacity: Double = 0.05
    static let glassLightHighlightEndOpacity: Double = 0.18

    // 类型：全局玻璃描边粗细。
    // 适用：lifeCard 外圈描边线宽。
    // 范围建议：0.3 到 1.2；越大边线越明显。
    static let glassLightHighlightLineWidth: CGFloat = 1
    static let glassDarkHighlightLineWidth: CGFloat = 0.55

    // 类型：全局玻璃阴影。
    // 适用：lifeCard 的投影；深色下主要用来拉开层级，不是制造白边。
    // opacity 范围建议：0.0 到 0.25；radius 范围建议：8 到 28；y 范围建议：4 到 16。
    static let glassLightShadowOpacity: Double = 0.055
    static let glassDarkShadowOpacity: Double = 0.18
    static let glassLightShadowRadius: CGFloat = 22
    static let glassDarkShadowRadius: CGFloat = 18
    static let glassLightShadowY: CGFloat = 12
    static let glassDarkShadowY: CGFloat = 10

    // 类型：底部弹出卡片 / 设置卡片边界。
    // 适用：sheetGlassPanel 的外边线和内高光，影响「我的」「编辑」「编辑资料」这类弹出卡片内部玻璃。
    // 范围建议：0.0 到 0.30；越大边界越明显。
    static let sheetLightBoundaryOpacity: Double = 0.08
    static let sheetDarkBoundaryOpacity: Double = 0.045
    static let sheetLightInnerHighlightOpacity: Double = 0.28
    static let sheetDarkInnerHighlightOpacity: Double = 0.035

    // 类型：底部弹出卡片 / 设置卡片边线粗细。
    // 适用：sheetGlassPanel 的外边线和内高光线宽。
    // 范围建议：0.3 到 0.9；越大边界越硬。
    static let sheetLightBoundaryLineWidth: CGFloat = 0.7
    static let sheetDarkBoundaryLineWidth: CGFloat = 0.5
    static let sheetLightInnerHighlightLineWidth: CGFloat = 0.6
    static let sheetDarkInnerHighlightLineWidth: CGFloat = 0.45

    // 类型：页面大卡片斜向光影测试。
    // 适用：今天页「记录一下」「时间线」这类系统纯色大卡片。
    // 方向：左下轻微压暗，右上轻微提亮；不是白边，也不是明显渐变装饰。
    // 范围建议：0.0 到 0.08；越大光影越明显。浅色建议比深色更弱。
    static let homeSectionLightSideLightingOpacity: Double = 0.004
    static let homeSectionDarkSideLightingOpacity: Double = 0.026

    // MARK: - 记录弹出卡片调试区
    // 两种卡片：
    // - 记录动作卡片：阅读 / 健身 / 早睡，只有一个「写点什么」框。
    // - 快速记录卡片：一个「标题」框 + 一个「写点什么」框。
    //
    // 三种状态：
    // - 未展开：刚弹出来的小高度卡片。
    // - 展开未编辑：用户把卡片上拉到大高度，但还没点输入框，没有键盘。
    // - 正在编辑：点进输入框，键盘出现。
    //
    // 不在这里调：左上「取消」、右上「完成」这类系统级小按钮。

    // === 1. 未展开：刚弹出来，还没上拉，也没点输入框 ===

    // 未展开：内容整体距离顶部。
    // 控制：图标 + 主标题 + 说明 + 输入框 这一整块。
    // 调大：整块往下。调小：整块往上。
    static let composerCollapsedContentTopPadding: CGFloat = 0

    // 未展开：内容区底部预留。
    // 控制：输入框底部和底部「完成记录」按钮区之间的距离。
    static let composerContentBottomPadding: CGFloat = 16

    // 未展开：说明文字到输入框的距离。
    // 控制：图标/标题/说明这一组，和下面输入框之间的距离。
    static let composerBlockSpacing: CGFloat = 18

    // 未展开：快速记录两个输入框之间的距离。
    // 只影响快速记录；记录动作卡片没有第二个输入框。
    static let composerInputSpacing: CGFloat = 10

    // 未展开：输入区等效总高度。
    // 记录动作卡片：单个「写点什么」框高度 = 这个数。
    // 快速记录卡片：「标题」框 + 中间距离 +「写点什么」框 = 这个数。
    static let composerActionNoteCollapsedHeight: CGFloat = 210

    // 未展开：快速记录「标题」框高度。
    // 剩下高度自动给快速记录的「写点什么」框。
    static let composerQuickTitleCollapsedHeight: CGFloat = 56

    // === 2. 展开未编辑：上拉到大卡片，但没有点输入框，没有键盘 ===

    // 展开未编辑：内容整体距离顶部。
    // 控制：图标 + 主标题 + 说明 + 输入框 这一整块。
    static let composerExpandedContentTopPadding: CGFloat = 0

    // 展开未编辑：内容区底部预留。
    // 控制：输入框底部和底部按钮区之间的距离。
    static let composerExpandedContentBottomPadding: CGFloat = 16

    // 展开未编辑：说明文字到输入框的距离。
    static let composerExpandedBlockSpacing: CGFloat = 18

    // 展开未编辑：快速记录两个输入框之间的距离。
    static let composerExpandedInputSpacing: CGFloat = 10

    // 展开未编辑：记录动作卡片「写点什么」框伸缩范围。
    // Min：空内容/短内容时的高度。Max：长内容最多长到的高度。
    static let composerActionNoteExpandedMinHeight: CGFloat = 210
    static let composerActionNoteExpandedMaxHeight: CGFloat = 500

    // 展开未编辑：快速记录「标题」框伸缩范围。
    static let composerQuickTitleExpandedMinHeight: CGFloat = 56
    static let composerQuickTitleExpandedMaxHeight: CGFloat = 124

    // 展开未编辑：快速记录「写点什么」框伸缩范围。
    static let composerQuickNoteExpandedMinHeight: CGFloat = 144
    static let composerQuickNoteExpandedMaxHeight: CGFloat = 366

    // === 3. 正在编辑：点进输入框，键盘出现 ===

    // 正在编辑：内容整体距离顶部。
    static let composerEditingContentTopPadding: CGFloat = 0

    // 正在编辑：内容区底部预留。
    static let composerEditingContentBottomPadding: CGFloat = 10

    // 正在编辑：快速记录「标题」框伸缩范围。
    static let composerQuickTitleMinHeight: CGFloat = 56
    static let composerQuickTitleMaxHeight: CGFloat = 164

    // 正在编辑：快速记录「写点什么」框伸缩范围。
    static let composerQuickNoteMinHeight: CGFloat = 144
    static let composerQuickNoteMaxHeight: CGFloat = 260

    // 正在编辑：记录动作卡片「写点什么」框伸缩范围。
    static let composerActionNoteMinHeight: CGFloat = 170
    static let composerActionNoteMaxHeight: CGFloat = 360

    // === 4. 底部固定按钮区：「完成记录」按钮 ===

    // 未展开：底部按钮区总高度。
    static let composerCompleteButtonAreaHeight: CGFloat = 58

    // 展开未编辑：底部按钮区总高度。
    static let composerExpandedCompleteButtonAreaHeight: CGFloat = 58

    // 未展开：「完成记录」按钮在按钮区里的上下留白。
    // top 调大：按钮往下。bottom 调大：按钮往上。
    static let composerCompleteButtonTopPadding: CGFloat = 10
    static let composerCompleteButtonBottomPadding: CGFloat = 20

    // 展开未编辑：「完成记录」按钮在按钮区里的上下留白。
    static let composerExpandedCompleteButtonTopPadding: CGFloat = 10
    static let composerExpandedCompleteButtonBottomPadding: CGFloat = 20

    // === 5. 今天页「编辑」卡片 ===

    // 编辑卡片：顶部距离。
    // 适用：点击今天页底部「编辑」后，弹出卡片里「选项」两个字到卡片内容顶部的距离。
    // 调大：「选项」整体往下。调小：「选项」整体往上。
    static let todayEditSheetContentTopPadding: CGFloat = 16

    // 编辑卡片：排序组件下边距。
    // 适用：「排序」组件结束后，到卡片底部的预留距离。
    // 调大：排序组件下方留白变多。调小：排序组件更靠近卡片底部。
    static let todayEditSheetSortBottomPadding: CGFloat = 0

    // MARK: - 最新调试区

    // 类型：今天页大标题顶部距离。
    // 适用：今天页「今天」大标题和头像这一整组 header。
    // 调大：今天大标题整体往下。调小：今天大标题整体往上。
    // 只移动今天页 ScrollView 内容顶部，不改变卡片内部排版、小标题或顶部渐变遮罩。
    static let todayHeaderTopInset: CGFloat = 30

    // 类型：今天页顶部小标题渐变遮罩长度。
    // 适用：今天页「今天」小标题出现时同步出现的透明渐变遮罩。
    // 只控制遮罩高度，不改变小标题位置；遮罩透明度跟随小标题出现进度。
    static let todayCollapsedTitleEdgeFadeHeight: CGFloat = 64

    // 类型：记录页顶部小标题渐变遮罩补偿长度。
    // 适用：记录页「全部记录」小标题。记录页使用系统 ToolbarItem(.principal)，
    // 系统导航层本身约多一层 44pt material，所以这里用 20pt 补偿，视觉总量接近今天页 64pt。
    // 调大：记录页遮罩更长。调小：记录页遮罩更短。
    static let recordsCollapsedTitleEdgeFadeHeight: CGFloat = 24

    // 类型：记录页顶部自定义渐变遮罩透明度补偿。
    // 适用：只调记录页我们自己加的 SystemEdgeFade，不影响系统导航栏 material、不影响小标题/选择按钮位置。
    // 范围：0...1。调大：自定义遮罩更明显、更不透明；调小：自定义遮罩更弱、更透明。
    // 说明：记录页系统 ToolbarItem 会额外叠一层导航 material，所以这里通常小于 1，用来抵消那层系统遮罩。
    static let recordsCollapsedTitleEdgeFadeOpacity: CGFloat = 0.12

    // 类型：记录页大标题顶部距离。
    // 适用：记录页「全部记录」这一整组 header，包括右侧「共几条」「日期」胶囊。
    // 调大：整组往下。调小：整组往上。
    // 只移动 header 整体，不改变日期分组、记录卡片、选择按钮、小标题或遮罩。
    static let recordsHeaderTopInset: CGFloat = 16

    // MARK: - 字号调试区（只改这里）

    // === 1. 页面标题与顶部按钮 ===

    // 页面大标题：今天页「今天」、记录页「全部记录」。
    static let typographyPageTitle: CGFloat = 34

    // 顶部小标题：滚动后顶部「今天 / 全部记录」，以及 sheet 顶部「我的 / 编辑资料 / 管理卡片」。
    static let typographyTopInlineTitle: CGFloat = 17

    // 顶部文字操作按钮：选择 / 取消 / 完成 / 保存 / 全选 / 删除。
    static let typographyTopActionButton: CGFloat = 17

    // 底部或小型文字操作按钮：今天页底部「编辑」。
    static let typographyEditButton: CGFloat = 15

    // === 2. 今天页大板块 ===

    // 大板块标题：记录一下 / 时间线。
    static let typographySectionTitle: CGFloat = 22

    // 大板块标题图标：记录一下 / 时间线左侧图标。
    static let typographySectionIcon: CGFloat = 18

    // 小胶囊文字：几条 / 共几条 / 日期等信息胶囊。
    static let typographyCapsuleText: CGFloat = 13

    // 三点按钮内容：记录一下右上角「...」。
    static let typographyEllipsisIcon: CGFloat = 15

    // === 3. 记录动作小卡片 ===

    // 小卡片图标：阅读 / 健身 / 早睡 / 快速记录。
    static let typographyActionTileIcon: CGFloat = 20

    // 小卡片主标题：阅读 / 健身 / 早睡 / 快速记录。
    static let typographyActionTileTitle: CGFloat = 18

    // 小卡片说明文字：把这一页读完 / 完成今天这组等。
    static let typographyActionTileSubtitle: CGFloat = 13

    // === 4. 今天页时间线 ===

    // 时间线条目前的小图标。
    static let typographyTimelineIcon: CGFloat = 12

    // 时间线条目标题：阅读 / 健身 / 早睡 / 快速记录。
    static let typographyTimelineTitle: CGFloat = 16

    // 时间线时间：HH:mm。
    static let typographyTimelineTime: CGFloat = 13

    // === 5. 设置类页面与编辑页选项 ===

    // 分组标题：隐私 / 记录 / 数据 / 关于 / 选项 / 排序。
    static let typographySettingsSectionTitle: CGFloat = 17

    // 设置行正文：启用 Face ID / 记录位置 / 本地保存 / 时间线 / 记录一下。
    static let typographySettingsRow: CGFloat = 17

    // 设置行图标。
    static let typographySettingsRowIcon: CGFloat = 17

    // 设置说明小字：玻璃卡片外的说明文本。
    static let typographySettingsFootnote: CGFloat = 14

    // 我的页面昵称。
    static let typographyProfileName: CGFloat = 20

    // === 6. 记录页列表 ===

    // 日期分组标题：2026年6月1日 星期一。
    static let typographyRecordsDateTitle: CGFloat = 17

    // 记录列表主标题。
    static let typographyRecordsListTitle: CGFloat = 17

    // 记录列表备注预览。
    static let typographyRecordsListNote: CGFloat = 15

    // 记录列表时间。
    static let typographyRecordsListTime: CGFloat = 12

    // 记录列表左侧图标。
    static let typographyRecordsListIcon: CGFloat = 15

    // 记录列表右侧箭头。
    static let typographyRecordsListChevron: CGFloat = 14

    // 记录页选择圆圈。
    static let typographyRecordsSelectionCircle: CGFloat = 24

    // 记录标签。
    static let typographyRecordsTag: CGFloat = 11

    // 记录页空状态图标。
    static let typographyEmptyStateIcon: CGFloat = 22

    // 记录页空状态标题。
    static let typographyEmptyStateTitle: CGFloat = 20

    // 记录页空状态说明。
    static let typographyEmptyStateSubtitle: CGFloat = 15

    // === 7. 弹出记录卡片 ===

    // 弹出记录卡片顶部图标。
    static let typographyComposerIcon: CGFloat = 21

    // 弹出记录卡片主标题：记录早睡 / 快速记录。
    static let typographyComposerTitle: CGFloat = 22

    // 弹出记录卡片说明文字。
    static let typographyComposerSubtitle: CGFloat = 15

    // 弹出记录卡片主按钮：完成记录。
    static let typographyComposerPrimaryAction: CGFloat = 17

    // 弹出记录卡片输入框文字。
    static let typographyComposerInput: CGFloat = 17

    // === 8. 记录详情 ===

    // 记录详情字段名：记录 / 时间。
    static let typographyDetailFieldLabel: CGFloat = 17

    // 记录详情标题输入。
    static let typographyDetailTitleInput: CGFloat = 17

    // 记录详情「写点什么」输入。
    static let typographyDetailBodyInput: CGFloat = 17

    // 记录详情坐标或辅助小字。
    static let typographyDetailCoordinate: CGFloat = 12

    // 记录详情删除按钮文字。
    static let typographyDetailDeleteAction: CGFloat = 17

}

enum AppHaptics {
    static func soft(intensity: Double) {
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.prepare()
        generator.impactOccurred(intensity: intensity)
    }

    static func lightOpenSurface() {
        soft(intensity: AppTuning.lightOpenSurfaceHapticIntensity)
    }

    static func dismissSurface() {
        soft(intensity: AppTuning.dismissSurfaceHapticIntensity)
    }
}
