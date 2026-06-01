import SwiftData
import SwiftUI

struct RecordCardView: View {
    let entry: RecordEntry
    var isSelecting = false
    var isSelected = false
    var onTap: (() -> Void)?
    var onSelectionToggle: (() -> Void)?

    private var sourceColor: Color {
        entry.source == .habit ? DesignTokens.softColor(named: "green") : DesignTokens.healthBlue
    }

    private var sourceIconName: String {
        return entry.source == .habit ? "checkmark.seal.fill" : "square.and.pencil"
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            icon

            VStack(alignment: .leading, spacing: 6) {
                Text(entry.title)
                    .font(AppTypography.recordsListTitle)
                    .lineLimit(2)

                if !entry.note.isEmpty {
                    Text(entry.note)
                        .font(AppTypography.recordsListNote)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }

                if !entry.tags.isEmpty {
                    tagRow
                }
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 10) {
                Text(AppDateText.time(entry.occurredAt))
                    .font(AppTypography.recordsListTime)
                    .foregroundStyle(.secondary)

                if isSelecting {
                    selectionIndicator
                }
            }
        }
        .padding(12)
        .nativeSolidCard(cornerRadius: 18)
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onTapGesture {
            if isSelecting {
                onSelectionToggle?()
            } else {
                onTap?()
            }
        }
    }

    private var icon: some View {
        let color = sourceColor
        return Image(systemName: sourceIconName)
            .font(AppTypography.recordsListIcon)
            .foregroundStyle(color)
            .frame(width: 34, height: 34)
            .background(color.opacity(0.14), in: Circle())
    }

    private var selectionIndicator: some View {
        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
            .font(AppTypography.recordsSelectionCircle)
            .foregroundStyle(isSelected ? DesignTokens.healthBlue : .secondary)
            .frame(width: 32, height: 32)
            .contentShape(Circle())
            .onTapGesture {
                onSelectionToggle?()
            }
            .accessibilityLabel(isSelected ? "已选择" : "未选择")
    }

    private var tagRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(entry.tags, id: \.self) { tag in
                    Text(tag)
                        .font(AppTypography.recordsTag)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .interactiveGlass(in: Capsule(), tint: .white.opacity(0.06))
                }
            }
        }
    }
}
