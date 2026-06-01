import SwiftUI

struct TodayTimelineView: View {
    let entries: [RecordEntry]
    let habitByID: [UUID: Habit]
    let onEntryTapped: (RecordEntry) -> Void

    var body: some View {
        HomeSectionCard(title: "时间线", systemImage: "circle.grid.cross.fill") {
            Text(entryCountText)
                .font(AppTypography.capsuleText)
                .foregroundStyle(.secondary)
                .frame(minWidth: 24)
                .flatElasticCapsule(horizontalPadding: 12, minHeight: 32)
        } content: {
            if entries.isEmpty {
                emptyState
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        TimelineRowView(
                            entry: entry,
                            habit: habit(for: entry),
                            isFirst: index == 0,
                            isLast: index == entries.count - 1,
                            onEntryTapped: onEntryTapped
                        )
                    }
                }
                .padding(.top, 2)
            }
        }
    }

    private var entryCountText: String {
        entries.count > 99 ? "\(entries.count)" : "\(entries.count)条"
    }

    private var emptyState: some View {
        Text("今天还没有记录")
            .font(.headline)
            .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
    }

    private func habit(for entry: RecordEntry) -> Habit? {
        guard let habitId = entry.habitId else { return nil }
        return habitByID[habitId]
    }

}

private struct TimelineRowView: View {
    let entry: RecordEntry
    let habit: Habit?
    let isFirst: Bool
    let isLast: Bool
    let onEntryTapped: (RecordEntry) -> Void

    @State private var isTapFeedbackVisible = false

    private var color: Color {
        if let habit {
            return DesignTokens.softColor(named: habit.colorName)
        }
        return entry.source == .habit ? DesignTokens.softColor(named: "green") : DesignTokens.healthBlue
    }

    private var iconName: String {
        if let habit {
            return habit.iconName
        }
        return entry.source == .habit ? "checkmark.seal.fill" : "square.and.pencil"
    }

    var body: some View {
        Button {
            showTapFeedback()
            AppHaptics.lightOpenSurface()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                onEntryTapped(entry)
            }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(spacing: 0) {
                    Rectangle()
                        .fill(isFirst ? Color.clear : Color.primary.opacity(0.06))
                        .frame(width: 2, height: 8)

                    Circle()
                        .fill(color.opacity(0.26))
                        .frame(width: 6, height: 6)

                    Rectangle()
                        .fill(isLast ? Color.clear : Color.primary.opacity(0.06))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
                .frame(width: 16, height: 48)
                .offset(x: -4)

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: iconName)
                            .font(AppTypography.timelineIcon)
                            .foregroundStyle(color.opacity(0.9))
                            .frame(width: 16, alignment: .center)

                        Text(entry.title)
                            .font(AppTypography.timelineTitle)
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                    }

                    Text(AppDateText.time(entry.occurredAt))
                        .font(AppTypography.timelineTime)
                        .foregroundStyle(.secondary)
                        .padding(.leading, 22)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(TimelineRowButtonStyle(isTapFeedbackVisible: isTapFeedbackVisible))
        .padding(.vertical, 2)
    }

    private func showTapFeedback() {
        withAnimation(.easeOut(duration: 0.08)) {
            isTapFeedbackVisible = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.easeOut(duration: 0.12)) {
                isTapFeedbackVisible = false
            }
        }
    }
}

private struct TimelineRowButtonStyle: ButtonStyle {
    let isTapFeedbackVisible: Bool

    func makeBody(configuration: Configuration) -> some View {
        let isHighlighted = configuration.isPressed || isTapFeedbackVisible

        configuration.label
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.primary.opacity(isHighlighted ? 0.075 : 0))
            }
            .scaleEffect(isHighlighted ? 0.992 : 1)
            .animation(.easeOut(duration: 0.12), value: isHighlighted)
    }
}
