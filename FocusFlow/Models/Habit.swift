//
//  Habit.swift
//  FocusFlow
//
//  Created by Ceren Çiğdem GÜNEŞ on 17.12.2026.
//

import Foundation
import SwiftData

@Model
final class Habit {
    @Attribute(.unique) var habitId: UUID
    var name: String
    var icon: String
    var colorHex: String
    var scheduleDays: [Int] // 1 = Sunday ... 7 = Saturday
    var reminderTime: Date?
    var isArchived: Bool
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \HabitLog.habit)
    var logs: [HabitLog] = []

    init(
        habitId: UUID = UUID(),
        name: String,
        icon: String = "checkmark.circle",
        colorHex: String = "#4F46E5",
        scheduleDays: [Int] = Array(1...7),
        reminderTime: Date? = nil,
        isArchived: Bool = false,
        createdAt: Date = Date()
    ) {
        self.habitId = habitId
        self.name = String(name.prefix(40))
        self.icon = icon
        self.colorHex = colorHex
        self.scheduleDays = scheduleDays
        self.reminderTime = reminderTime
        self.isArchived = isArchived
        self.createdAt = createdAt
    }

    func isScheduled(on date: Date, calendar: Calendar = .current) -> Bool {
        let weekday = calendar.component(.weekday, from: date)
        return scheduleDays.contains(weekday)
    }
}

@Model
final class HabitLog {
    @Attribute(.unique) var logId: UUID
    var day: Date // Start of day
    var completedAt: Date
    var habit: Habit?

    init(
        logId: UUID = UUID(),
        habit: Habit,
        day: Date,
        completedAt: Date = Date(),
        calendar: Calendar = .current
    ) {
        self.logId = logId
        self.habit = habit
        self.day = calendar.startOfDay(for: day)
        self.completedAt = completedAt
    }
}
