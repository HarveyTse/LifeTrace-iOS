import Foundation
import SwiftData

@Model
final class RecordEntry {
    @Attribute(.unique) var id: UUID
    var title: String
    var note: String
    var tags: [String]
    var occurredAt: Date
    private var sourceRawValue: String
    var habitId: UUID?
    var latitude: Double?
    var longitude: Double?
    var locationName: String?
    var createdAt: Date
    var updatedAt: Date

    var source: EntrySource {
        get { EntrySource(rawValue: sourceRawValue) ?? .manual }
        set { sourceRawValue = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        title: String,
        note: String = "",
        tags: [String] = [],
        occurredAt: Date = .now,
        source: EntrySource = .manual,
        habitId: UUID? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        locationName: String? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.note = note
        self.tags = tags
        self.occurredAt = occurredAt
        self.sourceRawValue = source.rawValue
        self.habitId = habitId
        self.latitude = latitude
        self.longitude = longitude
        self.locationName = locationName
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
