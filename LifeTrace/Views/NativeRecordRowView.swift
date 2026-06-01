import SwiftUI

struct NativeRecordRowView: View {
    let entry: RecordEntry
    var habit: Habit?
    var isSelecting = false
    var isSelected = false
    var onTap: (() -> Void)?
    var onSelectionToggle: (() -> Void)?

    private var sourceColor: Color {
        if let habit {
            return DesignTokens.softColor(named: habit.colorName)
        }
        return entry.source == .habit ? DesignTokens.softColor(named: "green") : DesignTokens.healthBlue
    }

    private var sourceIconName: String {
        if let habit {
            return habit.iconName
        }
        return entry.source == .habit ? "checkmark.seal.fill" : "square.and.pencil"
    }

    var body: some View {
        Button {
            if isSelecting {
                onSelectionToggle?()
            } else {
                onTap?()
            }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                icon
                    .offset(y: -6)

                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.title)
                        .font(AppTypography.recordsListTitle)
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    if !entry.note.isEmpty {
                        Text(entry.note)
                            .font(AppTypography.recordsListNote)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }

                    Text(AppDateText.time(entry.occurredAt))
                        .font(AppTypography.recordsListTime)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if isSelecting {
                    selectionIndicator
                        .padding(.top, 0)
                } else {
                    Image(systemName: "chevron.right")
                        .font(AppTypography.recordsListChevron)
                        .foregroundStyle(.tertiary)
                        .frame(width: 24, alignment: .trailing)
                        .padding(.top, 4)
                        .padding(.trailing, 4)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var icon: some View {
        Image(systemName: sourceIconName)
            .font(AppTypography.recordsListIcon)
            .foregroundStyle(sourceColor)
            .frame(width: 34, height: 34)
            .background(sourceColor.opacity(0.14), in: Circle())
    }

    private var selectionIndicator: some View {
        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
            .font(AppTypography.recordsSelectionCircle)
            .foregroundStyle(isSelected ? DesignTokens.healthBlue : Color.secondary.opacity(0.34))
            .frame(width: 32, height: 32)
            .accessibilityLabel(isSelected ? "已选择" : "未选择")
    }
}
