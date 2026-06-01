import Foundation
import SwiftData

enum SeedData {
    static func ensureDefaults(
        modelContext: ModelContext,
        habits: [Habit],
        settings: [AppSettings]
    ) {
        if settings.isEmpty {
            modelContext.insert(AppSettings())
        }

        if habits.filter({ !$0.isArchived }).isEmpty {
            restoreDefaultHabits(modelContext: modelContext, habits: habits)
        }
    }

    static func restoreDefaultHabits(modelContext: ModelContext, habits: [Habit]) {
        for defaultHabit in defaultHabits {
            if let existingHabit = habits.first(where: { $0.name == defaultHabit.name }) {
                existingHabit.iconName = defaultHabit.iconName
                existingHabit.colorName = defaultHabit.colorName
                existingHabit.subtitle = defaultHabit.subtitle
                existingHabit.isArchived = false
            } else {
                modelContext.insert(defaultHabit)
            }
        }
    }

    static var defaultHabits: [Habit] {
        [
            Habit(name: "阅读", iconName: "book.fill", colorName: "blue"),
            Habit(name: "健身", iconName: "figure.strengthtraining.traditional", colorName: "green"),
            Habit(name: "早睡", iconName: "moon.zzz.fill", colorName: "purple")
        ]
    }
}
