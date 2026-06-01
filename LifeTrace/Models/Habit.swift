import Foundation
import SwiftData

@Model
final class Habit {
    @Attribute(.unique) var id: UUID
    var name: String
    var iconName: String
    var colorName: String
    var subtitle: String?
    var isArchived: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        iconName: String,
        colorName: String,
        subtitle: String? = nil,
        isArchived: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.colorName = colorName
        self.subtitle = subtitle
        self.isArchived = isArchived
        self.createdAt = createdAt
    }
}
