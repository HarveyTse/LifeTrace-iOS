import SwiftData
import SwiftUI

struct AllRecordsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \RecordEntry.occurredAt, order: .reverse) private var entries: [RecordEntry]
    @Query private var habits: [Habit]

    @State private var editingEntry: RecordEntry?
    @State private var isShowingDatePicker = false
    @State private var isSelecting = false
    @State private var datePickerDate = Date()
    @State private var pendingScrollTarget: Date?
    @State private var selectedEntryIDs = Set<UUID>()
    @State private var scrollOffsetY: CGFloat = 0
    @State private var isRecordDetailBackdropActive = false

    private var groupedEntries: [(date: Date, entries: [RecordEntry])] {
        let grouped = Dictionary(grouping: entries) { entry in
            Calendar.current.startOfDay(for: entry.occurredAt)
        }

        return grouped
            .map { (date: $0.key, entries: $0.value.sorted { $0.occurredAt > $1.occurredAt }) }
            .sorted { $0.date > $1.date }
    }

    private var selectedEntries: [RecordEntry] {
        entries.filter { selectedEntryIDs.contains($0.id) }
    }

    private var visibleEntryIDs: Set<UUID> {
        Set(entries.map(\.id))
    }

    private var habitByID: [UUID: Habit] {
        Dictionary(uniqueKeysWithValues: habits.map { ($0.id, $0) })
    }

    private var collapseProgress: CGFloat {
        min(max((scrollOffsetY - 4) / 18, 0), 1)
    }

    var body: some View {
        NavigationStack {
            GeometryReader { viewport in
                ZStack(alignment: .top) {
                    RecordsGroupedList(
                        entries: entries,
                        groups: groupedEntries,
                        habitByID: habitByID,
                        isSelecting: isSelecting,
                        selectedEntryIDs: selectedEntryIDs,
                        pendingScrollTarget: $pendingScrollTarget,
                        locale: AppLocale.preferred,
                        datePickerDate: $datePickerDate,
                        isShowingDatePicker: $isShowingDatePicker,
                        scrollOffsetY: $scrollOffsetY,
                        onEntryTap: { entry in
                            AppHaptics.lightOpenSurface()
                            isRecordDetailBackdropActive = true
                            editingEntry = entry
                        },
                        onSelectionToggle: { entry in
                            toggleSelection(for: entry)
                        },
                        onDelete: { entry in
                            delete(entry)
                        }
                    )
                    .cardDepthBackdrop(isActive: isRecordDetailBackdropActive)

                    if isSelecting {
                        RecordSelectionBar(
                            isAllSelected: allVisibleEntriesSelected,
                            selectedCount: selectedEntryIDs.count,
                            isDeleteDisabled: selectedEntryIDs.isEmpty,
                            onToggleAll: toggleAllSelection,
                            onDeleteConfirmed: deleteSelectedEntries
                        )
                            .padding(.horizontal, DesignTokens.pagePadding)
                            .padding(.bottom, 24)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .overlay(alignment: .top) {
                    recordsCollapsedFadeOverlay(safeAreaTop: viewport.safeAreaInsets.top)
                }
            }
            .recordsDatePickerOverlay(
                isPresented: $isShowingDatePicker,
                selectedDate: $datePickerDate,
                locale: AppLocale.preferred,
                onDateSelected: { date in
                    scrollToNearestDate(date)
                }
            )
            .background(AppLiquidBackground())
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    recordsCollapsedToolbarTitle
                }

                ToolbarItem(placement: .topBarTrailing) {
                    recordsSelectionButton
                }
            }
            .sheet(item: $editingEntry, onDismiss: {
                isRecordDetailBackdropActive = false
            }) { entry in
                RecordEditorView(entry: entry)
                    .presentationBackground {
                        EditSheetGlassBackground()
                    }
            }
        }
    }

    private func recordsCollapsedFadeOverlay(safeAreaTop: CGFloat) -> some View {
        SystemEdgeFade(
            edge: .top,
            height: safeAreaTop + AppTuning.recordsCollapsedTitleEdgeFadeHeight
        )
        .opacity(collapseProgress * AppTuning.recordsCollapsedTitleEdgeFadeOpacity)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea(edges: .top)
        .allowsHitTesting(false)
    }

    private var recordsCollapsedToolbarTitle: some View {
        Text("全部记录")
            .font(AppTypography.topInlineTitle)
            .foregroundStyle(Color.primary.opacity(collapseProgress))
            .accessibilityHidden(collapseProgress <= 0.08)
    }

    @ViewBuilder
    private var recordsSelectionButton: some View {
        if !entries.isEmpty {
            if isSelecting {
                Button {
                    AppHaptics.lightOpenSurface()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                        selectedEntryIDs.removeAll()
                        isSelecting.toggle()
                    }
                } label: {
                    Text("取消")
                        .topBarCancelActionStyle()
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    AppHaptics.lightOpenSurface()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                        isSelecting.toggle()
                    }
                } label: {
                    Text("选择")
                        .topBarConfirmActionStyle()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var allVisibleEntriesSelected: Bool {
        !entries.isEmpty && visibleEntryIDs.isSubset(of: selectedEntryIDs)
    }

    private func delete(_ entry: RecordEntry) {
        modelContext.delete(entry)
        selectedEntryIDs.remove(entry.id)
    }

    private func deleteSelectedEntries() {
        let selected = selectedEntries
        selected.forEach { modelContext.delete($0) }
        selectedEntryIDs.subtract(selected.map(\.id))

        if selectedEntryIDs.isEmpty {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                isSelecting = false
            }
        }
    }

    private func toggleSelection(for entry: RecordEntry) {
        withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
            if selectedEntryIDs.contains(entry.id) {
                selectedEntryIDs.remove(entry.id)
            } else {
                selectedEntryIDs.insert(entry.id)
            }
        }
    }

    private func toggleAllSelection() {
        withAnimation(.spring(response: 0.25, dampingFraction: 0.88)) {
            if allVisibleEntriesSelected {
                selectedEntryIDs.subtract(visibleEntryIDs)
            } else {
                selectedEntryIDs = visibleEntryIDs
            }
        }
    }

    private func scrollToNearestDate(_ date: Date) {
        guard let targetDate = nearestGroupDate(to: date) else { return }
        pendingScrollTarget = targetDate
    }

    private func nearestGroupDate(to date: Date) -> Date? {
        let selectedDay = Calendar.current.startOfDay(for: date)

        if groupedEntries.contains(where: { Calendar.current.isDate($0.date, inSameDayAs: selectedDay) }) {
            return selectedDay
        }

        return groupedEntries.min { first, second in
            abs(first.date.timeIntervalSince(selectedDay)) < abs(second.date.timeIntervalSince(selectedDay))
        }?.date
    }
}

private struct RecordsGroupedList: View {
    let entries: [RecordEntry]
    let groups: [(date: Date, entries: [RecordEntry])]
    let habitByID: [UUID: Habit]
    let isSelecting: Bool
    let selectedEntryIDs: Set<UUID>
    @Binding var pendingScrollTarget: Date?
    let locale: Locale
    @Binding var datePickerDate: Date
    @Binding var isShowingDatePicker: Bool
    @Binding var scrollOffsetY: CGFloat
    let onEntryTap: (RecordEntry) -> Void
    let onSelectionToggle: (RecordEntry) -> Void
    let onDelete: (RecordEntry) -> Void

    private let dayHeaderTopPadding: CGFloat = 14
    private let dayHeaderBottomPadding: CGFloat = 4

    var body: some View {
        ScrollViewReader { scrollProxy in
            List {
                RecordsHeaderView(
                    entriesCount: entries.count,
                    defaultDate: groups.first?.date ?? Date(),
                    datePickerDate: $datePickerDate,
                    isShowingDatePicker: $isShowingDatePicker
                )
                .listRowInsets(EdgeInsets(top: AppTuning.recordsHeaderTopInset, leading: 0, bottom: 0, trailing: 0))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)

                if entries.isEmpty {
                    Section {
                        RecordsEmptyState()
                    }
                } else {
                    ForEach(groups, id: \.date) { group in
                        RecordsDayHeader(group: group, locale: locale)
                            .id(group.date)
                            .listRowInsets(EdgeInsets(top: dayHeaderTopPadding, leading: 0, bottom: dayHeaderBottomPadding, trailing: 0))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)

                        Section {
                            ForEach(Array(group.entries.enumerated()), id: \.element.id) { index, entry in
                                NativeRecordRowView(
                                    entry: entry,
                                    habit: habit(for: entry),
                                    isSelecting: isSelecting,
                                    isSelected: selectedEntryIDs.contains(entry.id),
                                    onTap: {
                                        onEntryTap(entry)
                                    },
                                    onSelectionToggle: {
                                        onSelectionToggle(entry)
                                    }
                                )
                                .padding(.top, index == 0 ? 6 : 0)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    if !isSelecting {
                                        Button(role: .destructive) {
                                            onDelete(entry)
                                        } label: {
                                            Image(systemName: "trash")
                                        }
                                        .tint(.red)
                                    }
                                }
                                .contextMenu {
                                    Button {
                                        onEntryTap(entry)
                                    } label: {
                                        Label("编辑", systemImage: "pencil")
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(6)
            .scrollContentBackground(.hidden)
            .contentMargins(.top, 0, for: .scrollContent)
            .contentMargins(.bottom, DesignTokens.bottomEdgeFadeHeight + (isSelecting ? 70 : 0), for: .scrollContent)
            .trackVerticalScrollOffset($scrollOffsetY)
            .onChange(of: pendingScrollTarget) { _, targetDate in
                guard let targetDate else { return }
                withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                    scrollProxy.scrollTo(targetDate, anchor: .top)
                }
                pendingScrollTarget = nil
            }
        }
    }

    private func habit(for entry: RecordEntry) -> Habit? {
        guard let habitId = entry.habitId else { return nil }
        return habitByID[habitId]
    }
}

private struct RecordsHeaderView: View {
    let entriesCount: Int
    let defaultDate: Date
    @Binding var datePickerDate: Date
    @Binding var isShowingDatePicker: Bool

    private let horizontalPadding: CGFloat = 8

    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            Text("全部记录")
                .font(AppTypography.pageTitle)

            Spacer()

            HStack(spacing: 8) {
                RecordsSummaryChip(title: "共 \(entriesCount) 条", systemImage: "tray.full.fill")
                datePickerChip
            }
            .alignmentGuide(.lastTextBaseline) { dimensions in
                dimensions[.bottom] - 7
            }
        }
        .padding(.horizontal, horizontalPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .zIndex(30)
    }

    private var datePickerChip: some View {
        Button {
            datePickerDate = defaultDate
            withAnimation(.spring(response: 0.24, dampingFraction: 0.88)) {
                isShowingDatePicker.toggle()
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "calendar")
                Text("日期")
            }
            .font(AppTypography.capsuleText)
            .foregroundStyle(.secondary)
        }
        .flatCapsuleButtonStyle(horizontalPadding: 10, minHeight: 32)
        .anchorPreference(key: DatePickerChipAnchorKey.self, value: .bounds) { anchor in
            anchor
        }
    }
}

private struct RecordsDayHeader: View {
    let group: (date: Date, entries: [RecordEntry])
    let locale: Locale

    private let horizontalPadding: CGFloat = 8

    var body: some View {
        HStack(alignment: .center) {
            Text(formattedDate(group.date))
                .font(AppTypography.recordsDateTitle)
                .foregroundStyle(Color.secondary)

            Spacer()

            RecordsCountChip(title: "\(group.entries.count)条")
        }
        .padding(.horizontal, horizontalPadding)
    }

    private func formattedDate(_ date: Date) -> String {
        date.formatted(
            Date.FormatStyle()
                .year()
                .month(.wide)
                .day()
                .weekday(.wide)
                .locale(locale)
        )
    }
}

private struct RecordsEmptyState: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "archivebox.fill")
                .font(AppTypography.emptyStateIcon)
                .foregroundStyle(.secondary)
            Text("还没有任何记录")
                .font(AppTypography.emptyStateTitle)
            Text("回到今天页完成一次记录动作，或者写一条快速记录。")
                .font(AppTypography.emptyStateSubtitle)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
    }
}

private struct RecordSelectionBar: View {
    let isAllSelected: Bool
    let selectedCount: Int
    let isDeleteDisabled: Bool
    let onToggleAll: () -> Void
    let onDeleteConfirmed: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Button {
                onToggleAll()
            } label: {
                Text(isAllSelected ? "取消" : "全选")
                    .selectionBarCancelActionStyle()
            }
            .buttonStyle(.plain)

            Spacer()

            Text("已选 \(selectedCount) 条")
                .font(AppTypography.topActionButton)
                .foregroundStyle(.secondary)
                .frame(minWidth: 96, minHeight: 44)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(.white.opacity(0.22), lineWidth: 0.6)
                )
                .shadow(color: .black.opacity(0.035), radius: 10, x: 0, y: 6)
                .frame(maxWidth: .infinity, alignment: .center)

            Spacer()

            Menu {
                Button(role: .destructive) {
                    onDeleteConfirmed()
                } label: {
                    Text("删除 \(selectedCount) 条")
                }
            } label: {
                Text("删除")
                    .selectionBarDestructiveActionStyle()
            }
            .buttonStyle(.plain)
            .disabled(isDeleteDisabled)
        }
    }
}

private struct RecordsSummaryChip: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
            Text(title)
        }
        .font(AppTypography.capsuleText)
        .foregroundStyle(.secondary)
        .flatElasticCapsule(horizontalPadding: 10, minHeight: 32)
    }
}

private struct RecordsCountChip: View {
    let title: String

    var body: some View {
        Text(title)
            .font(AppTypography.capsuleText)
            .foregroundStyle(.secondary)
            .frame(minWidth: 24)
            .flatElasticCapsule(horizontalPadding: 12, minHeight: 32)
    }
}

private extension View {
    func recordsDatePickerOverlay(
        isPresented: Binding<Bool>,
        selectedDate: Binding<Date>,
        locale: Locale,
        onDateSelected: @escaping (Date) -> Void
    ) -> some View {
        overlayPreferenceValue(DatePickerChipAnchorKey.self) { anchor in
            GeometryReader { proxy in
                if isPresented.wrappedValue, let anchor {
                    RecordsDatePickerOverlay(
                        chipFrame: proxy[anchor],
                        containerSize: proxy.size,
                        isPresented: isPresented,
                        selectedDate: selectedDate,
                        locale: locale,
                        onDateSelected: onDateSelected
                    )
                }
            }
        }
    }

}

private struct RecordsDatePickerOverlay: View {
    let chipFrame: CGRect
    let containerSize: CGSize
    @Binding var isPresented: Bool
    @Binding var selectedDate: Date
    let locale: Locale
    let onDateSelected: (Date) -> Void

    private let gap: CGFloat = 4
    private let panelHeight: CGFloat = 390

    private var panelWidth: CGFloat {
        min(360, max(containerSize.width - DesignTokens.pagePadding * 2, 300))
    }

    private var panelCenter: CGPoint {
        let rightEdge = min(chipFrame.maxX, containerSize.width - DesignTokens.pagePadding)
        let centerX = max(rightEdge - panelWidth / 2, DesignTokens.pagePadding + panelWidth / 2)
        let centerY = chipFrame.maxY + gap + panelHeight / 2

        return CGPoint(x: centerX, y: centerY)
    }

    var body: some View {
        ZStack {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    close()
                }

            DatePickerFloatingPanel(
                selectedDate: $selectedDate,
                locale: locale,
                onDateSelected: { date in
                    onDateSelected(date)
                    close()
                }
            )
            .frame(width: panelWidth)
            .position(panelCenter)
            .transition(.opacity)
        }
        .zIndex(50)
    }

    private func close() {
        withAnimation(.easeInOut(duration: 0.18)) {
            isPresented = false
        }
    }
}

private struct DatePickerChipAnchorKey: PreferenceKey {
    static var defaultValue: Anchor<CGRect>?

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = nextValue() ?? value
    }
}

private struct DatePickerFloatingPanel: View {
    @Binding var selectedDate: Date
    let locale: Locale
    let onDateSelected: (Date) -> Void

    var body: some View {
        DatePicker("选择日期", selection: $selectedDate, displayedComponents: .date)
            .datePickerStyle(.graphical)
            .environment(\.locale, locale)
            .labelsHidden()
            .padding(18)
            .frame(height: 390)
            .lifeCard(cornerRadius: DesignTokens.largeCornerRadius, tint: .white.opacity(0.10))
            .shadow(color: .black.opacity(0.10), radius: 24, x: 0, y: 14)
            .onChange(of: selectedDate) { _, newValue in
                onDateSelected(newValue)
            }
    }
}
