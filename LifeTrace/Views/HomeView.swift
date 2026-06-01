import SwiftData
import SwiftUI
import CoreHaptics
import UIKit

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \RecordEntry.occurredAt, order: .reverse) private var entries: [RecordEntry]
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    @Query private var settings: [AppSettings]
    @EnvironmentObject private var privacyLock: PrivacyLockManager
    @StateObject private var locationRecorder = LocationRecorder()
    @AppStorage("LifeTrace.showTodayTimeline") private var showTodayTimeline = true
    @AppStorage("LifeTrace.todaySectionOrder") private var todaySectionOrder = TodaySectionKind.defaultStorageValue

    @State private var isShowingRecordEditor = false
    @State private var isShowingMySheet = false
    @State private var isShowingEditSheet = false
    @State private var editingEntry: RecordEntry?
    @State private var composingHabit: Habit?
    @State private var quickRecordDetent = PresentationDetent.height(470)
    @State private var checkInComposerDetent = PresentationDetent.height(470)
    @State private var recentCheckInName: String?
    @State private var checkInFeedbackToken = 0
    @State private var scrollOffsetY: CGFloat = 0
    @State private var todayContentHeight: CGFloat = 0
    @State private var isRecordActionBackdropActive = false

    private var todayEntries: [RecordEntry] {
        entries.filter { Calendar.current.isDateInToday($0.occurredAt) }
    }

    private var activeHabits: [Habit] {
        habits.filter { !$0.isArchived }
    }

    private var habitByID: [UUID: Habit] {
        Dictionary(uniqueKeysWithValues: habits.map { ($0.id, $0) })
    }

    private var collapseProgress: CGFloat {
        min(max((scrollOffsetY - 4) / 18, 0), 1)
    }

    private var isCollapsedTitleVisible: Bool {
        collapseProgress > 0.08
    }

    var body: some View {
        NavigationStack {
            GeometryReader { viewport in
                todayBackdropLayer
                    .overlay(alignment: .top) {
                        collapsedTitleFadeOverlay(title: "今天", safeAreaTop: viewport.safeAreaInsets.top)
                    }
            }
            .background(AppLiquidBackground())
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .onChange(of: isCollapsedTitleVisible) { _, isVisible in
                if isVisible {
                    playCollapsedTitleHaptic()
                }
            }
            .sheet(isPresented: $isShowingRecordEditor, onDismiss: {
                isRecordActionBackdropActive = false
                AppHaptics.dismissSurface()
            }) {
                QuickRecordSheet(
                    isExpanded: quickRecordDetent == .large
                ) { title, note in
                    Task {
                        await createManualEntry(title: title, note: note)
                    }
                }
                .presentationDetents([.height(470), .large], selection: $quickRecordDetent)
                .presentationDragIndicator(.hidden)
                .presentationBackground {
                    EditSheetGlassBackground()
                }
            }
            .sheet(item: $editingEntry, onDismiss: {
                isRecordActionBackdropActive = false
            }) { entry in
                RecordEditorView(entry: entry)
                    .presentationBackground {
                        EditSheetGlassBackground()
                    }
            }
            .sheet(item: $composingHabit, onDismiss: {
                isRecordActionBackdropActive = false
                AppHaptics.dismissSurface()
            }) { habit in
                CheckInComposerSheet(
                    habit: habit,
                    isExpanded: checkInComposerDetent == .large
                ) { note in
                    Task {
                        await createHabitEntry(habit, note: note)
                    }
                }
                .presentationDetents([.height(470), .large], selection: $checkInComposerDetent)
                .presentationDragIndicator(.hidden)
                .presentationBackground {
                    EditSheetGlassBackground()
                }
            }
            .onChange(of: composingHabit == nil) { _, isNil in
                if isNil {
                    isRecordActionBackdropActive = false
                }
            }
            .sheet(isPresented: $isShowingMySheet, onDismiss: {
                isRecordActionBackdropActive = false
                AppHaptics.dismissSurface()
            }) {
                MySheetView()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.hidden)
                    .presentationBackground {
                        EditSheetGlassBackground()
                    }
            }
            .sheet(isPresented: $isShowingEditSheet, onDismiss: {
                isRecordActionBackdropActive = false
                AppHaptics.dismissSurface()
            }) {
                TodayPageEditSheet()
                    .presentationDetents([.height(350)])
                    .presentationDragIndicator(.hidden)
                    .presentationBackground {
                        EditSheetGlassBackground()
                    }
            }
            .alert("位置权限未开启", isPresented: $locationRecorder.authorizationDenied) {
                Button("去设置") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("开启后，记录会保存大概位置，方便以后生成足迹地图。")
            }
            .sensoryFeedback(.success, trigger: checkInFeedbackToken)
            .overlay(alignment: .bottom) {
                if let recentCheckInName {
                    checkInToast(recentCheckInName)
                        .padding(.bottom, 86)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .onAppear {
                restoreDefaultHabitsIfNeeded()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center) {
                Text("今天")
                    .font(AppTypography.pageTitle)

                Spacer()

                Button {
                    playOpenSurfaceHaptic()
                    isRecordActionBackdropActive = true
                    isShowingMySheet = true
                } label: {
                    avatarButton
                }
                .buttonStyle(.plain)
                .frame(width: 48, height: 48)
                .floatingInteractiveGlass(in: Circle())
                .contentShape(Circle())
                .accessibilityLabel("我的")
            }
            .padding(.leading, 5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var todaySectionsToShow: [TodaySectionKind] {
        TodaySectionKind.sections(from: todaySectionOrder).filter { section in
            section != .timeline || showTodayTimeline
        }
    }

    private var todayBackdropLayer: some View {
        ZStack(alignment: .top) {
            ZStack {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        Color.clear
                            .frame(height: 1)
                            .background(
                                GeometryReader { proxy in
                                    Color.clear.preference(
                                        key: ScrollOffsetPreferenceKey.self,
                                        value: max(-proxy.frame(in: .named("todayScroll")).minY, 0)
                                    )
                                }
                            )

                        VStack(alignment: .leading, spacing: 18) {
                            header

                            VStack(alignment: .leading, spacing: 22) {
                                ForEach(todaySectionsToShow) { section in
                                    todaySection(section)
                                }
                            }
                        }
                        .background(
                            GeometryReader { proxy in
                                Color.clear.preference(
                                    key: TodayContentHeightPreferenceKey.self,
                                    value: proxy.size.height
                                )
                            }
                        )

                        Button {
                            playOpenSurfaceHaptic()
                            isRecordActionBackdropActive = true
                            isShowingEditSheet = true
                        } label: {
                            Text("编辑")
                                .font(AppTypography.editButton)
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                        }
                        .buttonStyle(.plain)
                        .floatingInteractiveGlass(in: Capsule())
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                        .zIndex(2)
                    }
                    .padding(.horizontal, DesignTokens.pagePadding)
                    .padding(.top, AppTuning.todayHeaderTopInset)
                    .padding(.bottom, DesignTokens.bottomEdgeFadeHeight)
                }
                .coordinateSpace(name: "todayScroll")
                .trackVerticalScrollOffset($scrollOffsetY)
                .onPreferenceChange(ScrollOffsetPreferenceKey.self) { newValue in
                    scrollOffsetY = max(scrollOffsetY, newValue)
                }
                .onPreferenceChange(TodayContentHeightPreferenceKey.self) { todayContentHeight = $0 }
            }
            .cardDepthBackdrop(isActive: isRecordActionBackdropActive)
        }
    }

    private func collapsedTitleFadeOverlay(title: String, safeAreaTop: CGFloat) -> some View {
        ZStack(alignment: .top) {
            SystemEdgeFade(
                edge: .top,
                height: safeAreaTop + AppTuning.todayCollapsedTitleEdgeFadeHeight
            )
            .opacity(collapseProgress)
            .frame(maxWidth: .infinity, alignment: .top)

            Text(title)
                .font(AppTypography.topInlineTitle)
                .foregroundStyle(Color.primary.opacity(collapseProgress))
                .padding(.top, safeAreaTop + 12)
                .frame(maxWidth: .infinity, alignment: .top)
                .accessibilityHidden(!isCollapsedTitleVisible)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea(edges: .top)
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func todaySection(_ section: TodaySectionKind) -> some View {
        switch section {
        case .record:
            QuickCheckInPanelView(
                habits: activeHabits,
                onHabitTapped: { habit in
                    playOpenSurfaceHaptic()
                    isRecordActionBackdropActive = true
                    composingHabit = habit
                },
                onQuickRecordTapped: {
                    playOpenSurfaceHaptic()
                    isRecordActionBackdropActive = true
                    isShowingRecordEditor = true
                },
                onPanelSheetOpened: {
                    isRecordActionBackdropActive = true
                },
                onPanelSheetDismissed: {
                    isRecordActionBackdropActive = false
                }
            )
        case .timeline:
            TodayTimelineView(
                entries: todayEntries,
                habitByID: habitByID,
                onEntryTapped: { entry in
                    isRecordActionBackdropActive = true
                    editingEntry = entry
                }
            )
        }
    }

    private var avatarButton: some View {
        ZStack {
            if let data = settings.first?.avatarImageData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())
            } else {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.47, green: 0.68, blue: 0.95),
                                Color(red: 0.74, green: 0.83, blue: 0.94)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 36, height: 36)
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 28, weight: .regular))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white.opacity(0.95))
            }
        }
    }

    private func createHabitEntry(_ habit: Habit, note: String = "") async {
        let location = await recordedLocationIfNeeded()
        let entry = RecordEntry(
            title: habit.name,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            tags: [],
            occurredAt: .now,
            source: .habit,
            habitId: habit.id,
            latitude: location?.latitude,
            longitude: location?.longitude,
            locationName: location?.name
        )
        modelContext.insert(entry)
        showCheckInToast(habit.name)
    }

    private func createManualEntry(title: String, note: String) async {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let location = await recordedLocationIfNeeded()
        let entry = RecordEntry(
            title: cleanTitle.isEmpty ? "快速记录" : cleanTitle,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            tags: [],
            occurredAt: .now,
            source: .manual,
            latitude: location?.latitude,
            longitude: location?.longitude,
            locationName: location?.name
        )
        modelContext.insert(entry)
        showCheckInToast("快速记录")
    }

    private func recordedLocationIfNeeded() async -> RecordedLocation? {
        guard settings.first?.recordsLocationEnabled == true else { return nil }
        return await locationRecorder.requestRecordedLocation()
    }

    private func restoreDefaultHabitsIfNeeded() {
        guard activeHabits.isEmpty else { return }
        SeedData.restoreDefaultHabits(modelContext: modelContext, habits: habits)
        try? modelContext.save()
    }

    private func showCheckInToast(_ habitName: String) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
            recentCheckInName = habitName
            checkInFeedbackToken += 1
        }

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.5))
            withAnimation(.spring(response: 0.28, dampingFraction: 0.9)) {
                if recentCheckInName == habitName {
                    recentCheckInName = nil
                }
            }
        }
    }

    private func playCollapsedTitleHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.prepare()
        generator.impactOccurred(intensity: AppTuning.collapsedTitleHapticIntensity)
    }

    private func playOpenSurfaceHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.prepare()
        generator.impactOccurred(intensity: AppTuning.openSurfaceHapticIntensity)
    }

    private func checkInToast(_ habitName: String) -> some View {
        Label("已记录 \(habitName)", systemImage: "checkmark.circle.fill")
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .lifeCard(cornerRadius: 22, tint: .green.opacity(0.18))
    }
}

private struct CheckInComposerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let habit: Habit
    let isExpanded: Bool
    let onComplete: (String) -> Void
    @State private var note = ""
    @State private var focusedField: ComposerFocusField?

    var body: some View {
        ComposerSheetScaffold(
            isEditing: focusedField != nil,
            isExpanded: isExpanded,
            onCancel: {
                dismiss()
            },
            onComplete: {
                onComplete(note)
                dismiss()
            }
        ) {
            VStack(spacing: ComposerLayout.blockSpacing(isExpanded: isExpanded, isEditing: focusedField != nil)) {
                CheckInComposerHeader(habit: habit)
                    .contentShape(Rectangle())
                    .onTapGesture(perform: dismissEditing)

                checkInNoteInput

                Spacer(minLength: 0)
                    .contentShape(Rectangle())
                    .onTapGesture(perform: dismissEditing)
            }
            .padding(.horizontal, DesignTokens.pagePadding)
            .padding(.top, ComposerLayout.contentTopPadding(isExpanded: isExpanded, isEditing: focusedField != nil))
            .padding(.bottom, ComposerLayout.contentBottomPadding(isExpanded: isExpanded, isEditing: focusedField != nil))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }

    private func dismissEditing() {
        guard focusedField != nil else { return }
        withAnimation(.spring(response: 0.42, dampingFraction: 0.9)) {
            focusedField = nil
        }
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    @ViewBuilder
    private var checkInNoteInput: some View {
        let editor = ComposerTextEditor(
            text: $note,
            placeholder: "写点什么...",
            field: .note,
            focusedField: $focusedField,
            style: .long
        )
        .padding(ComposerLayout.longInputInnerPadding)
        .composerInputCard(cornerRadius: 22)

        if focusedField == nil {
            editor
                .frame(height: ComposerLayout.singleNoteHeight(note, isExpanded: isExpanded))
        } else {
            editor
                .frame(minHeight: ComposerLayout.singleNoteMinHeight, maxHeight: .infinity)
        }
    }
}

private struct CheckInComposerHeader: View {
    let habit: Habit

    var body: some View {
        let color = DesignTokens.softColor(named: habit.colorName)

        ComposerHeader(
            iconName: habit.iconName,
            iconColor: color.opacity(0.82),
            iconBackground: color.opacity(0.14),
            title: "记录\(habit.name)",
            subtitle: "可以留空，直接完成这次记录。"
        )
    }
}

private struct SheetHeaderBlock: View {
    let title: String
    let subtitle: String?

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.title2.weight(.bold))
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
    }
}

private struct QuickRecordSheet: View {
    @Environment(\.dismiss) private var dismiss
    let isExpanded: Bool
    let onComplete: (String, String) -> Void
    @State private var title = ""
    @State private var note = ""
    @State private var focusedField: ComposerFocusField?

    var body: some View {
        ComposerSheetScaffold(
            isEditing: focusedField != nil,
            isExpanded: isExpanded,
            onCancel: {
                dismiss()
            },
            onComplete: {
                onComplete(title, note)
                dismiss()
            }
        ) {
            Group {
                if focusedField == nil {
                    quickRecordContent
                } else {
                    ScrollView {
                        quickRecordContent
                    }
                    .scrollIndicators(.hidden)
                    .scrollDismissesKeyboard(.interactively)
                }
            }
        }
    }

    private var quickRecordContent: some View {
        Group {
            if focusedField == nil {
                VStack(spacing: ComposerLayout.blockSpacing(isExpanded: isExpanded, isEditing: false)) {
                    QuickRecordHeader()
                        .contentShape(Rectangle())
                        .onTapGesture(perform: dismissEditing)
                    quickRecordInputs

                    Spacer(minLength: 0)
                        .contentShape(Rectangle())
                        .onTapGesture(perform: dismissEditing)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            } else {
                VStack(spacing: ComposerLayout.blockSpacing(isExpanded: isExpanded, isEditing: true)) {
                    QuickRecordHeader()
                        .contentShape(Rectangle())
                        .onTapGesture(perform: dismissEditing)
                    quickRecordInputs

                    Spacer(minLength: 0)
                        .contentShape(Rectangle())
                        .onTapGesture(perform: dismissEditing)
                }
            }
        }
        .padding(.horizontal, DesignTokens.pagePadding)
        .padding(.top, ComposerLayout.contentTopPadding(isExpanded: isExpanded, isEditing: focusedField != nil))
        .padding(.bottom, ComposerLayout.contentBottomPadding(isExpanded: isExpanded, isEditing: focusedField != nil))
    }

    private func dismissEditing() {
        guard focusedField != nil else { return }
        withAnimation(.spring(response: 0.42, dampingFraction: 0.9)) {
            focusedField = nil
        }
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private var quickRecordInputs: some View {
        VStack(alignment: .leading, spacing: ComposerLayout.inputSpacing(isExpanded: isExpanded, isEditing: focusedField != nil)) {
            ComposerTextEditor(
                text: $title,
                placeholder: "标题",
                field: .title,
                focusedField: $focusedField,
                style: .short
            )
            .padding(ComposerLayout.shortInputInnerPadding)
            .frame(height: quickTitleHeight)
            .composerInputCard(cornerRadius: 18)

            ComposerTextEditor(
                text: $note,
                placeholder: "写点什么...",
                field: .note,
                focusedField: $focusedField,
                style: .long
            )
            .padding(ComposerLayout.longInputInnerPadding)
            .frame(height: quickNoteHeight)
            .composerInputCard(cornerRadius: 18)
        }
    }

    private var quickTitleHeight: CGFloat {
        guard focusedField != nil else {
            return ComposerLayout.quickTitleHeight(title, isExpanded: isExpanded)
        }

        let availableTextWidth = UIScreen.main.bounds.width
            - DesignTokens.pagePadding * 2
            - ComposerLayout.shortInputInnerPadding * 2
        let measuredHeight = ComposerLayout.measuredComposerTextHeight(title, width: availableTextWidth)
            + ComposerLayout.shortInputInnerPadding * 2
        return min(
            max(ComposerLayout.quickTitleMinHeight, measuredHeight),
            ComposerLayout.quickTitleMaxHeight
        )
    }

    private var quickNoteHeight: CGFloat {
        guard focusedField != nil else {
            return ComposerLayout.quickNoteHeight(note, isExpanded: isExpanded)
        }

        let availableTextWidth = UIScreen.main.bounds.width
            - DesignTokens.pagePadding * 2
            - ComposerLayout.longInputInnerPadding * 2
        let measuredHeight = ComposerLayout.measuredComposerTextHeight(note, width: availableTextWidth)
            + ComposerLayout.longInputInnerPadding * 2
        return min(
            max(ComposerLayout.quickNoteMinHeight, measuredHeight),
            ComposerLayout.quickNoteEditingMaxHeight
        )
    }
}

private struct QuickRecordHeader: View {
    var body: some View {
        ComposerHeader(
            iconName: "square.and.pencil",
            iconColor: .primary.opacity(0.48),
            iconBackground: Color(.tertiarySystemFill),
            title: "快速记录",
            subtitle: "简单记录一件事，也可以写点什么。"
        )
    }
}

private enum ComposerLayout {
    static let collapsedBlockSpacing: CGFloat = AppTuning.composerBlockSpacing
    static let expandedBlockSpacing: CGFloat = AppTuning.composerExpandedBlockSpacing
    static let collapsedInputSpacing: CGFloat = AppTuning.composerInputSpacing
    static let expandedInputSpacing: CGFloat = AppTuning.composerExpandedInputSpacing
    static let collapsedContentTopPadding: CGFloat = AppTuning.composerCollapsedContentTopPadding
    static let expandedContentTopPadding: CGFloat = AppTuning.composerExpandedContentTopPadding
    static let editingContentTopPadding: CGFloat = AppTuning.composerEditingContentTopPadding
    static let collapsedContentBottomPadding: CGFloat = AppTuning.composerContentBottomPadding
    static let expandedContentBottomPadding: CGFloat = AppTuning.composerExpandedContentBottomPadding
    static let editingContentBottomPadding: CGFloat = AppTuning.composerEditingContentBottomPadding
    static let collapsedButtonTopPadding: CGFloat = AppTuning.composerCompleteButtonTopPadding
    static let collapsedButtonBottomPadding: CGFloat = AppTuning.composerCompleteButtonBottomPadding
    static let expandedButtonTopPadding: CGFloat = AppTuning.composerExpandedCompleteButtonTopPadding
    static let expandedButtonBottomPadding: CGFloat = AppTuning.composerExpandedCompleteButtonBottomPadding
    static let collapsedCompleteButtonReservedHeight: CGFloat = AppTuning.composerCompleteButtonAreaHeight
    static let expandedCompleteButtonReservedHeight: CGFloat = AppTuning.composerExpandedCompleteButtonAreaHeight
    static let shortInputInnerPadding: CGFloat = 14
    static let longInputInnerPadding: CGFloat = 16
    static let shortHeight: CGFloat = 58
    static let shortFocusedHeight: CGFloat = 104
    static let quickNoteMinHeight: CGFloat = AppTuning.composerQuickNoteMinHeight
    static let quickNoteEditingMaxHeight: CGFloat = AppTuning.composerQuickNoteMaxHeight
    static let quickTitleCollapsedHeight: CGFloat = AppTuning.composerQuickTitleCollapsedHeight
    static let quickTitleExpandedMinHeight: CGFloat = AppTuning.composerQuickTitleExpandedMinHeight
    static let quickTitleExpandedMaxHeight: CGFloat = AppTuning.composerQuickTitleExpandedMaxHeight
    static let quickNoteExpandedMinHeight: CGFloat = AppTuning.composerQuickNoteExpandedMinHeight
    static let quickNoteExpandedMaxHeight: CGFloat = AppTuning.composerQuickNoteExpandedMaxHeight
    static let quickTitleMinHeight: CGFloat = AppTuning.composerQuickTitleMinHeight
    static let quickTitleMaxHeight: CGFloat = AppTuning.composerQuickTitleMaxHeight
    static let singleNoteCollapsedHeight: CGFloat = AppTuning.composerActionNoteCollapsedHeight
    static let singleNoteExpandedMinHeight: CGFloat = AppTuning.composerActionNoteExpandedMinHeight
    static let singleNoteExpandedMaxHeight: CGFloat = AppTuning.composerActionNoteExpandedMaxHeight
    static let singleNoteMinHeight: CGFloat = AppTuning.composerActionNoteMinHeight
    static let singleNoteEditingMaxHeight: CGFloat = AppTuning.composerActionNoteMaxHeight

    static func blockSpacing(isExpanded: Bool, isEditing: Bool) -> CGFloat {
        if isEditing {
            return expandedBlockSpacing
        }
        return isExpanded ? expandedBlockSpacing : collapsedBlockSpacing
    }

    static func inputSpacing(isExpanded: Bool, isEditing: Bool) -> CGFloat {
        if isEditing {
            return expandedInputSpacing
        }
        return isExpanded ? expandedInputSpacing : collapsedInputSpacing
    }

    static func completeButtonReservedHeight(isExpanded: Bool, isEditing: Bool) -> CGFloat {
        if isEditing {
            return expandedCompleteButtonReservedHeight
        }
        return isExpanded ? expandedCompleteButtonReservedHeight : collapsedCompleteButtonReservedHeight
    }

    static func buttonTopPadding(isExpanded: Bool, isEditing: Bool) -> CGFloat {
        if isEditing {
            return expandedButtonTopPadding
        }
        return isExpanded ? expandedButtonTopPadding : collapsedButtonTopPadding
    }

    static func buttonBottomPadding(isExpanded: Bool, isEditing: Bool) -> CGFloat {
        if isEditing {
            return expandedButtonBottomPadding
        }
        return isExpanded ? expandedButtonBottomPadding : collapsedButtonBottomPadding
    }

    static func singleNoteHeight(_ text: String, isExpanded: Bool) -> CGFloat {
        guard isExpanded else {
            return singleNoteCollapsedHeight
        }

        let measuredHeight = measuredComposerTextHeight(text, width: composerTextWidth(innerPadding: longInputInnerPadding))
            + longInputInnerPadding * 2
        return min(max(singleNoteExpandedMinHeight, measuredHeight), singleNoteExpandedMaxHeight)
    }

    static func quickTitleHeight(_ text: String, isExpanded: Bool) -> CGFloat {
        guard isExpanded else {
            return quickTitleCollapsedHeight
        }

        let measuredHeight = measuredComposerTextHeight(text, width: composerTextWidth(innerPadding: shortInputInnerPadding))
            + shortInputInnerPadding * 2
        return min(max(quickTitleExpandedMinHeight, measuredHeight), quickTitleExpandedMaxHeight)
    }

    static func quickNoteHeight(_ text: String, isExpanded: Bool) -> CGFloat {
        guard isExpanded else {
            let titleHeight = quickTitleHeight("", isExpanded: false)
            let spacing = inputSpacing(isExpanded: false, isEditing: false)
            return max(singleNoteCollapsedHeight - spacing - titleHeight, 44)
        }

        let measuredHeight = measuredComposerTextHeight(text, width: composerTextWidth(innerPadding: longInputInnerPadding))
            + longInputInnerPadding * 2
        return min(max(quickNoteExpandedMinHeight, measuredHeight), quickNoteExpandedMaxHeight)
    }

    static func contentTopPadding(isExpanded: Bool, isEditing: Bool) -> CGFloat {
        if isEditing {
            return editingContentTopPadding
        }
        return isExpanded ? expandedContentTopPadding : collapsedContentTopPadding
    }

    static func contentBottomPadding(isExpanded: Bool, isEditing: Bool) -> CGFloat {
        if isEditing {
            return editingContentBottomPadding
        }
        return isExpanded ? expandedContentBottomPadding : collapsedContentBottomPadding
    }

    static func measuredComposerTextHeight(_ text: String, width: CGFloat) -> CGFloat {
        guard !text.isEmpty else { return 0 }

        let font = UIFont.preferredFont(forTextStyle: .body)
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        let size = CGSize(width: max(width, 1), height: .greatestFiniteMagnitude)
        let bounds = NSString(string: text).boundingRect(
            with: size,
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: attributes,
            context: nil
        )
        return ceil(bounds.height)
    }

    private static func composerTextWidth(innerPadding: CGFloat) -> CGFloat {
        UIScreen.main.bounds.width - DesignTokens.pagePadding * 2 - innerPadding * 2
    }
}

private struct ComposerSheetScaffold<Content: View>: View {
    let isEditing: Bool
    let isExpanded: Bool
    let onCancel: () -> Void
    let onComplete: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ZStack(alignment: .top) {
                    VStack(spacing: 0) {
                        content
                            .frame(
                                maxWidth: .infinity,
                                maxHeight: isEditing ? .infinity : max(proxy.size.height - ComposerLayout.completeButtonReservedHeight(isExpanded: isExpanded, isEditing: isEditing), 0),
                                alignment: .top
                            )

                        if !isEditing {
                            ComposerCompleteButton(isExpanded: isExpanded, isEditing: isEditing, action: onComplete)
                                .frame(height: ComposerLayout.completeButtonReservedHeight(isExpanded: isExpanded, isEditing: isEditing), alignment: .top)
                                .background(Color.clear)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: onCancel) {
                        Text("取消")
                            .topBarCancelActionStyle()
                    }
                    .buttonStyle(.plain)
                }
                if isEditing {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(action: onComplete) {
                            Text("完成")
                                .topBarConfirmActionStyle()
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .presentationBackground {
                EditSheetGlassBackground()
            }
        }
    }
}

private struct ComposerHeader: View {
    let iconName: String
    let iconColor: Color
    let iconBackground: Color
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: iconName)
                .font(AppTypography.composerIcon)
                .foregroundStyle(iconColor)
                .frame(width: 46, height: 46)
                .background(iconBackground, in: Circle())

            Text(title)
                .font(AppTypography.composerTitle)

            Text(subtitle)
                .font(AppTypography.composerSubtitle)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
}

private struct ComposerCompleteButton: View {
    let isExpanded: Bool
    let isEditing: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("完成记录")
                .font(AppTypography.composerPrimaryAction)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 5)
        }
        .adaptivePrimaryAction()
        .padding(.horizontal, DesignTokens.pagePadding)
        .padding(.top, ComposerLayout.buttonTopPadding(isExpanded: isExpanded, isEditing: isEditing))
        .padding(.bottom, ComposerLayout.buttonBottomPadding(isExpanded: isExpanded, isEditing: isEditing))
    }
}

private struct ComposerInputCard: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        content
            .background(inputColor, in: shape)
            .overlay {
                shape
                    .stroke(.primary.opacity(colorScheme == .dark ? 0.08 : 0.045), lineWidth: 0.8)
            }
    }

    private var inputColor: Color {
        colorScheme == .dark ? Color(.secondarySystemGroupedBackground) : Color(.systemBackground)
    }
}

private enum ComposerFocusField: Hashable {
    case title
    case note
}

private enum ComposerEditorStyle {
    case short
    case long
}

private struct ComposerTextEditor: View {
    @Binding var text: String
    let placeholder: String
    let field: ComposerFocusField
    @Binding var focusedField: ComposerFocusField?
    let style: ComposerEditorStyle

    var body: some View {
        let isFocused = focusedField == field

        ZStack(alignment: .topLeading) {
            ComposerTextView(
                text: $text,
                field: field,
                focusedField: $focusedField,
                style: style
            )
            .padding(.top, textTopPadding(isFocused: isFocused))

            if text.isEmpty {
                Text(placeholder)
                    .font(.body)
                    .foregroundStyle(.tertiary)
                    .padding(.top, placeholderTopPadding(isFocused: isFocused))
                    .allowsHitTesting(false)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture {
            focusedField = field
        }
    }

    private func textTopPadding(isFocused: Bool) -> CGFloat {
        switch style {
        case .short:
            return isFocused ? 0 : 4
        case .long:
            return 0
        }
    }

    private func placeholderTopPadding(isFocused: Bool) -> CGFloat {
        switch style {
        case .short:
            return isFocused ? 0 : 4
        case .long:
            return 0
        }
    }
}

private struct ComposerTextView: UIViewRepresentable {
    @Binding var text: String
    let field: ComposerFocusField
    @Binding var focusedField: ComposerFocusField?
    let style: ComposerEditorStyle

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.backgroundColor = .clear
        textView.font = .preferredFont(forTextStyle: .body)
        textView.textColor = .label
        textView.tintColor = UIColor(DesignTokens.healthBlue)
        textView.adjustsFontForContentSizeCategory = true
        textView.isScrollEnabled = true
        textView.alwaysBounceVertical = true
        textView.keyboardDismissMode = .interactive
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.contentInset = .zero
        textView.scrollIndicatorInsets = .zero
        textView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        textView.setContentHuggingPriority(.defaultLow, for: .vertical)
        textView.returnKeyType = .default
        return textView
    }

    func updateUIView(_ textView: UITextView, context: Context) {
        if textView.text != text {
            textView.text = text
        }
        if focusedField == field, !textView.isFirstResponder {
            textView.becomeFirstResponder()
        } else if focusedField != field, textView.isFirstResponder {
            textView.resignFirstResponder()
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(
            text: $text,
            field: field,
            focusedField: $focusedField,
            style: style
        )
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        @Binding private var text: String
        private let field: ComposerFocusField
        private let style: ComposerEditorStyle
        @Binding private var focusedField: ComposerFocusField?

        init(
            text: Binding<String>,
            field: ComposerFocusField,
            focusedField: Binding<ComposerFocusField?>,
            style: ComposerEditorStyle
        ) {
            _text = text
            self.field = field
            self.style = style
            _focusedField = focusedField
        }

        func textViewDidChange(_ textView: UITextView) {
            text = textView.text
        }

        func textViewDidBeginEditing(_ textView: UITextView) {
            focusedField = field
        }

        func textViewDidEndEditing(_ textView: UITextView) {
            if focusedField == field {
                focusedField = nil
            }
        }

        func textView(
            _ textView: UITextView,
            shouldChangeTextIn range: NSRange,
            replacementText text: String
        ) -> Bool {
            return true
        }
    }
}

private extension View {
    func composerInputCard(cornerRadius: CGFloat) -> some View {
        modifier(ComposerInputCard(cornerRadius: cornerRadius))
    }
}

private struct MySheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var privacyLock: PrivacyLockManager
    @Query private var settings: [AppSettings]
    @Query private var entries: [RecordEntry]

    @State private var isShowingClearConfirmation = false
    @State private var isShowingProfileEditor = false
    @State private var isProfileEditorBackdropActive = false
    @State private var nicknameDraft = ""

    private var appSettings: AppSettings? {
        settings.first
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: DesignTokens.settingsSectionSpacing) {
                        profileCard
                        securityCard
                        recordSettingsCard
                        dataCard
                        aboutCard
                    }
                    .padding(.horizontal, DesignTokens.pagePadding)
                    .padding(.top, AppTuning.todayEditSheetContentTopPadding)
                    .padding(.bottom, 24)
                    .frame(maxHeight: .infinity, alignment: .top)
                }
            }
            .cardDepthBackdrop(isActive: isProfileEditorBackdropActive)
            .background(Color.clear)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("我的")
                        .font(AppTypography.sheetTitle)
                }
            }
            .sheet(isPresented: $isShowingProfileEditor, onDismiss: {
                isProfileEditorBackdropActive = false
                AppHaptics.dismissSurface()
            }) {
                ProfileEditSheet(
                    appSettings: appSettings,
                    nicknameDraft: $nicknameDraft,
                    avatarPreview: { avatarPreview }
                )
                .presentationDetents([.height(360), .large])
                .presentationDragIndicator(.hidden)
                .presentationBackground {
                    EditSheetGlassBackground()
                }
            }
            .alert("确认清空全部记录？", isPresented: $isShowingClearConfirmation) {
                Button("取消", role: .cancel) {}
                Button("清空", role: .destructive) {
                    entries.forEach { modelContext.delete($0) }
                }
            } message: {
                Text("只删除已经创建的事件记录，这将无法恢复。")
            }
            .onAppear {
                nicknameDraft = appSettings?.nickname ?? "Harvey"
            }
        }
    }

    private var profileCard: some View {
        Button {
            AppHaptics.soft(intensity: AppTuning.openSurfaceHapticIntensity)
            nicknameDraft = appSettings?.nickname ?? "Harvey"
            isProfileEditorBackdropActive = true
            isShowingProfileEditor = true
        } label: {
            HStack(spacing: 14) {
                avatarPreview

                Text(appSettings?.nickname.isEmpty == false ? appSettings?.nickname ?? "Harvey" : "Harvey")
                    .font(AppTypography.profileName)
                    .foregroundStyle(.primary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.tertiary)
                    .frame(width: 28, height: 28)
                    .padding(.trailing, 4)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 15)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .nativeSolidCard(cornerRadius: 22)
    }

    private var avatarPreview: some View {
        ZStack {
            if let data = appSettings?.avatarImageData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
            } else {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.47, green: 0.68, blue: 0.95),
                                Color(red: 0.74, green: 0.83, blue: 0.94)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 36, weight: .regular))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white.opacity(0.95))
            }
        }
        .frame(width: 58, height: 58)
        .interactiveGlass(in: Circle(), tint: .white.opacity(0.1))
    }

    private var securityCard: some View {
        settingsSection(
            title: "隐私",
            footer: "开启后，进入日迹需要先验证 Face ID。"
        ) {
            VStack(spacing: 0) {
                Toggle("启用 Face ID", isOn: Binding(
                    get: { appSettings?.privacyLockEnabled ?? false },
                    set: { newValue in
                        appSettings?.privacyLockEnabled = newValue
                        appSettings?.updatedAt = .now
                        if newValue {
                            privacyLock.isUnlocked = true
                        } else {
                            privacyLock.lock()
                        }
                    }
                ))
                .font(AppTypography.settingsRow)
                .tint(.green)
                .settingsRowFrame()

                if appSettings?.privacyLockEnabled == true {
                    Divider().opacity(0.55)

                    HStack(alignment: .center, spacing: 6) {
                        Text("锁定时间")
                            .font(AppTypography.settingsRow)
                            .foregroundStyle(.primary)
                        Spacer()
                        Menu {
                            ForEach(LockTimeout.allCases) { timeout in
                                Button {
                                    appSettings?.lockTimeout = timeout
                                    appSettings?.updatedAt = .now
                                } label: {
                                    HStack {
                                        Text(timeout.title)
                                        if (appSettings?.lockTimeout ?? .oneMinute) == timeout {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack(alignment: .center, spacing: 6) {
                                Text((appSettings?.lockTimeout ?? .oneMinute).title)
                                    .font(AppTypography.settingsRow)
                                    .foregroundStyle(.secondary)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(.trailing, 8)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .settingsRowFrame()
                }
            }
        }
    }

    private var recordSettingsCard: some View {
        settingsSection(
            title: "记录",
            footer: "开启后，记录会保存当前位置，便于之后回看。"
        ) {
            VStack(spacing: 0) {
                Toggle("记录位置", isOn: Binding(
                    get: { appSettings?.recordsLocationEnabled ?? false },
                    set: { newValue in
                        appSettings?.recordsLocationEnabled = newValue
                        appSettings?.updatedAt = .now
                    }
                ))
                .font(AppTypography.settingsRow)
                .tint(.green)
                .settingsRowFrame()
            }
        }
    }

    private var dataCard: some View {
        settingsSection(
            title: "数据",
            footer: "所有记录只保存在这台 iPhone，不会上传。"
        ) {
            VStack(spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text("本地保存")
                        .font(AppTypography.settingsRow)
                    Spacer()
                    Text("不上传")
                        .font(AppTypography.settingsRow)
                        .foregroundStyle(.secondary)
                        .padding(.trailing, 8)
                }
                .settingsRowFrame()

                Divider().opacity(0.55)

                Button(role: .destructive) {
                    AppHaptics.soft(intensity: AppTuning.openSurfaceHapticIntensity)
                    isShowingClearConfirmation = true
                } label: {
                    HStack {
                        Text("清空全部记录")
                            .font(AppTypography.settingsRow)
                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .settingsRowFrame()
            }
        }
    }

    private var aboutCard: some View {
        settingsSection(title: "关于") {
            VStack(spacing: 0) {
                settingsValueRow(title: "App", value: "日迹")
                Divider().opacity(0.55)
                settingsValueRow(title: "版本", value: "1.0")
            }
        }
    }

    private func settingsSection<Content: View>(
        title: String,
        footer: String? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(title)
                .font(AppTypography.settingsSectionTitle)
                .foregroundStyle(.secondary)
                .padding(.leading, 18)
            content()
                .padding(.horizontal, 18)
                .padding(.vertical, 2)
                .nativeSolidCard(cornerRadius: 22)
            if let footer {
                Text(footer)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 18)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func settingsValueRow(title: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(AppTypography.settingsRow)
            Spacer()
            Text(value)
                .font(AppTypography.settingsRow)
                .foregroundStyle(.secondary)
                .padding(.trailing, 8)
        }
        .settingsRowFrame()
    }

}

private extension View {
    func settingsRowFrame() -> some View {
        self.frame(height: 48, alignment: .center)
    }
}

private struct ProfileEditSheet<AvatarPreview: View>: View {
    @Environment(\.dismiss) private var dismiss

    let appSettings: AppSettings?
    @Binding var nicknameDraft: String
    let avatarPreview: () -> AvatarPreview
    @State private var isShowingImagePicker = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .center, spacing: 30) {
                Button {
                    isShowingImagePicker = true
                } label: {
                    VStack(spacing: 10) {
                        avatarPreview()
                            .scaleEffect(1.28)
                            .frame(width: 88, height: 88)
                        Text("点击编辑")
                            .font(AppTypography.settingsRow)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                TextField("昵称", text: $nicknameDraft)
                    .font(AppTypography.settingsSectionTitle)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 15)
                    .frame(maxWidth: .infinity)
                    .nativeSolidCard(cornerRadius: 22)

                Spacer()
            }
            .padding(DesignTokens.pagePadding)
            .background(Color.clear)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("编辑资料")
                        .font(AppTypography.sheetTitle)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        appSettings?.nickname = nicknameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                        appSettings?.updatedAt = .now
                        dismiss()
                    } label: {
                        Text("完成")
                            .topBarConfirmActionStyle()
                    }
                    .buttonStyle(.plain)
                }
            }
            .sheet(isPresented: $isShowingImagePicker) {
                AvatarImagePicker { image in
                    appSettings?.avatarImageData = image.jpegData(compressionQuality: 0.9)
                    appSettings?.updatedAt = .now
                }
                .ignoresSafeArea()
            }
        }
    }
}

private struct AvatarImagePicker: UIViewControllerRepresentable {
    let onImagePicked: (UIImage) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onImagePicked: onImagePicked)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let onImagePicked: (UIImage) -> Void

        init(onImagePicked: @escaping (UIImage) -> Void) {
            self.onImagePicked = onImagePicked
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            let image = (info[.editedImage] ?? info[.originalImage]) as? UIImage
            if let image {
                onImagePicked(image)
            }
            picker.dismiss(animated: true)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}

private struct TodayPageEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("LifeTrace.showTodayTimeline") private var showTimeline = true
    @AppStorage("LifeTrace.todaySectionOrder") private var storedOrder = TodaySectionKind.defaultStorageValue
    @State private var sections = TodaySectionKind.defaultOrder

    var body: some View {
        NavigationStack {
            ZStack {
                VStack(alignment: .leading, spacing: DesignTokens.settingsSectionSpacing) {
                    editSheetSection(
                        "选项",
                        footer: "关闭后，今天页不显示时间线。"
                    ) {
                        Toggle(isOn: $showTimeline) {
                            editSheetRowLabel(
                                title: "时间线",
                                systemImage: TodaySectionKind.timeline.iconName
                            )
                        }
                        .tint(.green)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 15)
                        .nativeSolidCard(cornerRadius: 22)
                    }

                    editSheetSection("排序") {
                        List {
                            ForEach(sections) { section in
                                editSheetRowLabel(
                                    title: section.title,
                                    systemImage: section.iconName
                                )
                                .frame(maxWidth: .infinity, minHeight: 58, maxHeight: 58, alignment: .leading)
                                .listRowInsets(EdgeInsets(top: 0, leading: 18, bottom: 0, trailing: 10))
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                            }
                            .onMove { source, destination in
                                sections.move(fromOffsets: source, toOffset: destination)
                                storedOrder = TodaySectionKind.storageValue(for: sections)
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .scrollDisabled(true)
                        .frame(height: 116)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .environment(\.editMode, .constant(.active))
                        .nativeSolidCard(cornerRadius: 22)
                        .overlay(alignment: .center) {
                            Rectangle()
                                .fill(.primary.opacity(0.12))
                                .frame(height: 0.7)
                                .padding(.horizontal, 18)
                                .allowsHitTesting(false)
                        }
                    }

                    Color.clear
                        .frame(height: AppTuning.todayEditSheetSortBottomPadding)
                }
                .padding(.horizontal, DesignTokens.pagePadding)
                .padding(.top, AppTuning.todayEditSheetContentTopPadding)
                .frame(maxHeight: .infinity, alignment: .top)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Text("完成")
                            .topBarConfirmActionStyle()
                    }
                    .buttonStyle(.plain)
                }
            }
            .onAppear {
                sections = TodaySectionKind.sections(from: storedOrder)
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .presentationBackground {
                EditSheetGlassBackground()
            }
        }
    }

    private func editSheetSection<Content: View>(
        _ title: String,
        footer: String? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(title)
                .font(AppTypography.settingsSectionTitle)
                .foregroundStyle(.secondary)
                .padding(.leading, 18)

            content()

            if let footer {
                Text(footer)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 18)
                    .padding(.top, 2)
            }
        }
    }

    private func editSheetRowLabel(title: String, systemImage: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(AppTypography.settingsRowIcon)
                .frame(width: 23, height: 23)
            Text(title)
                .font(AppTypography.settingsRow)
        }
        .foregroundStyle(.primary)
    }
}

private enum TodaySectionKind: String, CaseIterable, Identifiable {
    case record
    case timeline

    var id: String { rawValue }

    var title: String {
        switch self {
        case .record: return "记录一下"
        case .timeline: return "时间线"
        }
    }

    var iconName: String {
        switch self {
        case .record: return "checkmark.seal.fill"
        case .timeline: return "circle.grid.cross.fill"
        }
    }

    static let defaultOrder: [TodaySectionKind] = [.record, .timeline]
    static let defaultStorageValue = storageValue(for: defaultOrder)

    static func sections(from storageValue: String) -> [TodaySectionKind] {
        let parsed = storageValue
            .split(separator: ",")
            .compactMap { TodaySectionKind(rawValue: String($0)) }
        let merged = parsed + defaultOrder.filter { !parsed.contains($0) }
        return Array(merged.prefix(defaultOrder.count))
    }

    static func storageValue(for sections: [TodaySectionKind]) -> String {
        sections.map(\.rawValue).joined(separator: ",")
    }
}

struct HapticLabPanel: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                HomeSectionCard(title: "震动样本", systemImage: "waveform.path.ecg") {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)
                        ],
                        spacing: 10
                    ) {
                        ForEach(HapticSample.all) { sample in
                            Button {
                                HapticPlayer.play(sample)
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("\(sample.id). \(sample.title)")
                                        .font(AppTypography.timelineTitle)
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                    Text(sample.subtitle)
                                        .font(AppTypography.timelineTime)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .frame(maxWidth: .infinity, minHeight: 64, alignment: .topLeading)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .sheetGlassPanel(cornerRadius: 18, tint: .white.opacity(0.08))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(DesignTokens.pagePadding)
                .padding(.vertical, 18)
            }
            .background(Color.clear)
        }
    }
}

private struct TodayContentHeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

private struct HapticSample: Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    let kind: HapticKind

    static let all: [HapticSample] = [
        HapticSample(id: 1, title: "选择", subtitle: "轻轻切换、选中", kind: .selection),
        HapticSample(id: 2, title: "轻触", subtitle: "很轻的点按", kind: .impact(.light)),
        HapticSample(id: 3, title: "中触", subtitle: "明确点击、确认", kind: .impact(.medium)),
        HapticSample(id: 4, title: "重触", subtitle: "强一点的落点", kind: .impact(.heavy)),
        HapticSample(id: 5, title: "柔软", subtitle: "柔和、低冲击", kind: .impact(.soft)),
        HapticSample(id: 6, title: "清脆", subtitle: "硬朗、干脆", kind: .impact(.rigid)),
        HapticSample(id: 7, title: "成功", subtitle: "完成、有结果", kind: .notification(.success)),
        HapticSample(id: 8, title: "提醒", subtitle: "注意、需确认", kind: .notification(.warning)),
        HapticSample(id: 9, title: "错误", subtitle: "失败、阻止", kind: .notification(.error)),
        HapticSample(id: 10, title: "轻触 55", subtitle: "克制但能感知", kind: .impactIntensity(.light, 0.55)),
        HapticSample(id: 11, title: "轻触 90", subtitle: "轻触里的明确版", kind: .impactIntensity(.light, 0.9)),
        HapticSample(id: 12, title: "中触 60", subtitle: "适中确认", kind: .impactIntensity(.medium, 0.6)),
        HapticSample(id: 13, title: "中触 100", subtitle: "扎实确认", kind: .impactIntensity(.medium, 1.0)),
        HapticSample(id: 14, title: "柔软 80", subtitle: "温和但明显", kind: .impactIntensity(.soft, 0.8)),
        HapticSample(id: 15, title: "清脆 85", subtitle: "干净落点", kind: .impactIntensity(.rigid, 0.85)),
        HapticSample(id: 16, title: "轻完成", subtitle: "轻触后成功", kind: .sequence([.impact(.light), .notification(.success)])),
        HapticSample(id: 17, title: "小成就", subtitle: "两次上扬反馈", kind: .sequence([.impact(.soft), .impact(.medium)])),
        HapticSample(id: 18, title: "确认保存", subtitle: "干脆确认感", kind: .sequence([.selection, .impact(.rigid)])),
        HapticSample(id: 19, title: "干净完成", subtitle: "轻、短、完成", kind: .core(.cleanDone)),
        HapticSample(id: 20, title: "获得感", subtitle: "微微上扬", kind: .core(.rewardLift)),
        HapticSample(id: 21, title: "柔和弹回", subtitle: "像玻璃回弹", kind: .core(.softBounce)),
        HapticSample(id: 22, title: "快速记录", subtitle: "轻点即记下", kind: .core(.quickCapture)),
        HapticSample(id: 23, title: "保存落点", subtitle: "稳稳落下", kind: .core(.saveDrop)),
        HapticSample(id: 24, title: "解锁通过", subtitle: "轻开门感", kind: .core(.unlockPass)),
        HapticSample(id: 25, title: "切换段落", subtitle: "分段控件感", kind: .core(.sectionSwitch)),
        HapticSample(id: 26, title: "拖拽吸附", subtitle: "排序归位", kind: .core(.snapIntoPlace)),
        HapticSample(id: 27, title: "温和提醒", subtitle: "不刺耳提醒", kind: .core(.softWarning)),
        HapticSample(id: 28, title: "删除确认", subtitle: "严肃但不吓人", kind: .core(.deleteConfirm)),
        HapticSample(id: 29, title: "连击推进", subtitle: "连续完成节奏", kind: .core(.progressTicks)),
        HapticSample(id: 30, title: "轻喜悦", subtitle: "有一点开心", kind: .core(.tinyJoy)),
        HapticSample(id: 31, title: "阅读收束", subtitle: "读完一页", kind: .core(.readingClose)),
        HapticSample(id: 32, title: "深度阅读", subtitle: "沉静完成", kind: .core(.deepRead)),
        HapticSample(id: 33, title: "健身完成", subtitle: "强一点成就", kind: .core(.workoutDone)),
        HapticSample(id: 34, title: "跑步节奏", subtitle: "轻快推进", kind: .core(.runRhythm)),
        HapticSample(id: 35, title: "力量训练", subtitle: "稳、重、落地", kind: .core(.strengthSet)),
        HapticSample(id: 36, title: "早睡放下", subtitle: "柔和沉下去", kind: .core(.sleepSettle)),
        HapticSample(id: 37, title: "起床启动", subtitle: "轻快唤醒", kind: .core(.wakeStart)),
        HapticSample(id: 38, title: "喝水补给", subtitle: "清爽一下", kind: .core(.waterRefresh)),
        HapticSample(id: 39, title: "吃药提醒", subtitle: "稳重确认", kind: .core(.medicineCheck)),
        HapticSample(id: 40, title: "情绪记录", subtitle: "柔软落点", kind: .core(.moodLog)),
        HapticSample(id: 41, title: "灵感闪现", subtitle: "轻亮一下", kind: .core(.ideaSpark)),
        HapticSample(id: 42, title: "快速想法", subtitle: "马上抓住", kind: .core(.thoughtCapture)),
        HapticSample(id: 43, title: "亲密记录", subtitle: "私密、柔和", kind: .core(.intimateSoft)),
        HapticSample(id: 44, title: "健康检查", subtitle: "可信确认", kind: .core(.healthCheck)),
        HapticSample(id: 45, title: "体重记录", subtitle: "稳定落点", kind: .core(.weightLog)),
        HapticSample(id: 46, title: "位置足迹", subtitle: "定位落针", kind: .core(.locationPin)),
        HapticSample(id: 47, title: "拍照记录", subtitle: "快门轻触", kind: .core(.photoSnap)),
        HapticSample(id: 48, title: "完成一组", subtitle: "小闭环", kind: .core(.setComplete)),
        HapticSample(id: 49, title: "连续打卡", subtitle: "连胜节奏", kind: .core(.streakPlus)),
        HapticSample(id: 50, title: "复盘结束", subtitle: "一天收尾", kind: .core(.reviewClose)),
        HapticSample(id: 51, title: "强单点", subtitle: "短、硬、明确", kind: .core(.boldSingle)),
        HapticSample(id: 52, title: "完成双点", subtitle: "确认闭环", kind: .core(.boldDoubleDone)),
        HapticSample(id: 53, title: "推进三连", subtitle: "连续向前", kind: .core(.boldTripleProgress)),
        HapticSample(id: 54, title: "稳重长按", subtitle: "沉稳落地", kind: .core(.boldHold)),
        HapticSample(id: 55, title: "下沉收束", subtitle: "结束、放下", kind: .core(.boldSettleDown)),
        HapticSample(id: 56, title: "上扬成就", subtitle: "完成后抬起", kind: .core(.boldLiftUp)),
        HapticSample(id: 57, title: "警示两下", subtitle: "删除、风险", kind: .core(.boldWarning)),
        HapticSample(id: 58, title: "柔和强版", subtitle: "柔但能感觉到", kind: .core(.boldSoft)),
        HapticSample(id: 59, title: "落针定位", subtitle: "先点后落地", kind: .core(.boldPinDrop)),
        HapticSample(id: 60, title: "连胜强版", subtitle: "明显的奖励感", kind: .core(.boldStreak))
    ]
}

private enum HapticKind {
    case selection
    case impact(UIImpactFeedbackGenerator.FeedbackStyle)
    case impactIntensity(UIImpactFeedbackGenerator.FeedbackStyle, CGFloat)
    case notification(UINotificationFeedbackGenerator.FeedbackType)
    case sequence([HapticKind])
    case core(CoreHapticPreset)
}

private enum CoreHapticPreset {
    case cleanDone
    case rewardLift
    case softBounce
    case quickCapture
    case saveDrop
    case unlockPass
    case sectionSwitch
    case snapIntoPlace
    case softWarning
    case deleteConfirm
    case progressTicks
    case tinyJoy
    case readingClose
    case deepRead
    case workoutDone
    case runRhythm
    case strengthSet
    case sleepSettle
    case wakeStart
    case waterRefresh
    case medicineCheck
    case moodLog
    case ideaSpark
    case thoughtCapture
    case intimateSoft
    case healthCheck
    case weightLog
    case locationPin
    case photoSnap
    case setComplete
    case streakPlus
    case reviewClose
    case boldSingle
    case boldDoubleDone
    case boldTripleProgress
    case boldHold
    case boldSettleDown
    case boldLiftUp
    case boldWarning
    case boldSoft
    case boldPinDrop
    case boldStreak
}

private enum HapticPlayer {
    private static var engine: CHHapticEngine?

    @MainActor
    static func play(_ sample: HapticSample) {
        play(sample.kind)
    }

    @MainActor
    private static func play(_ kind: HapticKind) {
        switch kind {
        case .selection:
            let generator = UISelectionFeedbackGenerator()
            generator.prepare()
            generator.selectionChanged()
        case .impact(let style):
            let generator = UIImpactFeedbackGenerator(style: style)
            generator.prepare()
            generator.impactOccurred()
        case .impactIntensity(let style, let intensity):
            let generator = UIImpactFeedbackGenerator(style: style)
            generator.prepare()
            generator.impactOccurred(intensity: intensity)
        case .notification(let type):
            let generator = UINotificationFeedbackGenerator()
            generator.prepare()
            generator.notificationOccurred(type)
        case .sequence(let kinds):
            Task { @MainActor in
                for (index, kind) in kinds.enumerated() {
                    if index > 0 {
                        try? await Task.sleep(for: .milliseconds(95))
                    }
                    play(kind)
                }
            }
        case .core(let preset):
            playCorePreset(preset)
        }
    }

    @MainActor
    private static func playCorePreset(_ preset: CoreHapticPreset) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }

        do {
            if engine == nil {
                engine = try CHHapticEngine()
            }
            try engine?.start()
            let pattern = try CHHapticPattern(events: events(for: preset), parameters: [])
            let player = try engine?.makePlayer(with: pattern)
            try player?.start(atTime: 0)
        } catch {
            play(.impact(.light))
        }
    }

    private static func events(for preset: CoreHapticPreset) -> [CHHapticEvent] {
        switch preset {
        case .cleanDone:
            return [transient(0, intensity: 0.68, sharpness: 0.62), transient(0.075, intensity: 0.45, sharpness: 0.48)]
        case .rewardLift:
            return [transient(0, intensity: 0.46, sharpness: 0.42), transient(0.075, intensity: 0.62, sharpness: 0.62), transient(0.15, intensity: 0.48, sharpness: 0.52)]
        case .softBounce:
            return [transient(0, intensity: 0.58, sharpness: 0.28), transient(0.105, intensity: 0.36, sharpness: 0.22)]
        case .quickCapture:
            return [transient(0, intensity: 0.58, sharpness: 0.78), transient(0.055, intensity: 0.38, sharpness: 0.54)]
        case .saveDrop:
            return [transient(0, intensity: 0.42, sharpness: 0.48), transient(0.085, intensity: 0.76, sharpness: 0.4)]
        case .unlockPass:
            return [transient(0, intensity: 0.38, sharpness: 0.34), continuous(0.035, duration: 0.13, intensity: 0.34, sharpness: 0.32)]
        case .sectionSwitch:
            return [transient(0, intensity: 0.5, sharpness: 0.68)]
        case .snapIntoPlace:
            return [transient(0, intensity: 0.36, sharpness: 0.32), transient(0.08, intensity: 0.68, sharpness: 0.58)]
        case .softWarning:
            return [transient(0, intensity: 0.46, sharpness: 0.28), transient(0.14, intensity: 0.56, sharpness: 0.36)]
        case .deleteConfirm:
            return [transient(0, intensity: 0.72, sharpness: 0.82), transient(0.11, intensity: 0.48, sharpness: 0.62)]
        case .progressTicks:
            return [transient(0, intensity: 0.38, sharpness: 0.5), transient(0.075, intensity: 0.46, sharpness: 0.56), transient(0.15, intensity: 0.56, sharpness: 0.64)]
        case .tinyJoy:
            return [transient(0, intensity: 0.4, sharpness: 0.42), transient(0.065, intensity: 0.56, sharpness: 0.68), transient(0.13, intensity: 0.38, sharpness: 0.48)]
        case .readingClose:
            return [transient(0, intensity: 0.42, sharpness: 0.34), continuous(0.04, duration: 0.08, intensity: 0.22, sharpness: 0.24)]
        case .deepRead:
            return [continuous(0, duration: 0.14, intensity: 0.28, sharpness: 0.18), transient(0.15, intensity: 0.42, sharpness: 0.28)]
        case .workoutDone:
            return [transient(0, intensity: 0.72, sharpness: 0.62), transient(0.09, intensity: 0.62, sharpness: 0.48)]
        case .runRhythm:
            return [transient(0, intensity: 0.42, sharpness: 0.58), transient(0.075, intensity: 0.5, sharpness: 0.62), transient(0.15, intensity: 0.42, sharpness: 0.58)]
        case .strengthSet:
            return [transient(0, intensity: 0.82, sharpness: 0.42), continuous(0.04, duration: 0.08, intensity: 0.38, sharpness: 0.28)]
        case .sleepSettle:
            return [transient(0, intensity: 0.38, sharpness: 0.18), continuous(0.05, duration: 0.16, intensity: 0.22, sharpness: 0.12)]
        case .wakeStart:
            return [transient(0, intensity: 0.35, sharpness: 0.55), transient(0.07, intensity: 0.52, sharpness: 0.7)]
        case .waterRefresh:
            return [transient(0, intensity: 0.34, sharpness: 0.72), transient(0.055, intensity: 0.38, sharpness: 0.82), transient(0.11, intensity: 0.22, sharpness: 0.62)]
        case .medicineCheck:
            return [transient(0, intensity: 0.58, sharpness: 0.36), transient(0.12, intensity: 0.42, sharpness: 0.3)]
        case .moodLog:
            return [continuous(0, duration: 0.1, intensity: 0.2, sharpness: 0.16), transient(0.11, intensity: 0.36, sharpness: 0.24)]
        case .ideaSpark:
            return [transient(0, intensity: 0.34, sharpness: 0.88), transient(0.05, intensity: 0.26, sharpness: 0.7)]
        case .thoughtCapture:
            return [transient(0, intensity: 0.54, sharpness: 0.75), transient(0.065, intensity: 0.34, sharpness: 0.5)]
        case .intimateSoft:
            return [continuous(0, duration: 0.12, intensity: 0.24, sharpness: 0.12), transient(0.13, intensity: 0.34, sharpness: 0.2)]
        case .healthCheck:
            return [transient(0, intensity: 0.52, sharpness: 0.34), transient(0.1, intensity: 0.44, sharpness: 0.36)]
        case .weightLog:
            return [transient(0, intensity: 0.62, sharpness: 0.28), transient(0.08, intensity: 0.34, sharpness: 0.2)]
        case .locationPin:
            return [transient(0, intensity: 0.36, sharpness: 0.76), transient(0.085, intensity: 0.66, sharpness: 0.48)]
        case .photoSnap:
            return [transient(0, intensity: 0.54, sharpness: 0.9), transient(0.055, intensity: 0.26, sharpness: 0.5)]
        case .setComplete:
            return [transient(0, intensity: 0.5, sharpness: 0.48), transient(0.075, intensity: 0.58, sharpness: 0.5)]
        case .streakPlus:
            return [transient(0, intensity: 0.34, sharpness: 0.44), transient(0.065, intensity: 0.46, sharpness: 0.56), transient(0.13, intensity: 0.62, sharpness: 0.68)]
        case .reviewClose:
            return [transient(0, intensity: 0.42, sharpness: 0.3), continuous(0.06, duration: 0.12, intensity: 0.26, sharpness: 0.18), transient(0.19, intensity: 0.4, sharpness: 0.26)]
        case .boldSingle:
            return [transient(0, intensity: 1.0, sharpness: 1.0)]
        case .boldDoubleDone:
            return [transient(0, intensity: 0.78, sharpness: 0.78), transient(0.11, intensity: 0.95, sharpness: 0.62)]
        case .boldTripleProgress:
            return [transient(0, intensity: 0.62, sharpness: 0.62), transient(0.085, intensity: 0.78, sharpness: 0.72), transient(0.17, intensity: 0.95, sharpness: 0.82)]
        case .boldHold:
            return [transient(0, intensity: 0.82, sharpness: 0.38), continuous(0.035, duration: 0.22, intensity: 0.58, sharpness: 0.28), transient(0.27, intensity: 0.72, sharpness: 0.34)]
        case .boldSettleDown:
            return [transient(0, intensity: 0.84, sharpness: 0.42), continuous(0.06, duration: 0.2, intensity: 0.48, sharpness: 0.18)]
        case .boldLiftUp:
            return [continuous(0, duration: 0.08, intensity: 0.34, sharpness: 0.22), transient(0.09, intensity: 0.74, sharpness: 0.58), transient(0.18, intensity: 0.92, sharpness: 0.86)]
        case .boldWarning:
            return [transient(0, intensity: 0.95, sharpness: 0.92), transient(0.18, intensity: 0.95, sharpness: 0.92)]
        case .boldSoft:
            return [continuous(0, duration: 0.16, intensity: 0.62, sharpness: 0.12), transient(0.17, intensity: 0.68, sharpness: 0.24)]
        case .boldPinDrop:
            return [transient(0, intensity: 0.56, sharpness: 0.96), transient(0.13, intensity: 1.0, sharpness: 0.5)]
        case .boldStreak:
            return [transient(0, intensity: 0.55, sharpness: 0.55), transient(0.08, intensity: 0.72, sharpness: 0.66), transient(0.16, intensity: 0.92, sharpness: 0.78), transient(0.27, intensity: 0.7, sharpness: 0.48)]
        }
    }

    private static func transient(_ time: TimeInterval, intensity: Float, sharpness: Float) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            ],
            relativeTime: time
        )
    }

    private static func continuous(_ time: TimeInterval, duration: TimeInterval, intensity: Float, sharpness: Float) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            ],
            relativeTime: time,
            duration: duration
        )
    }
}

private struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
