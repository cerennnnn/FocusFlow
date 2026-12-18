//
//  DailySummary.swift
//  FocusFlow
//
//  Created by Ceren Çiğdem GÜNEŞ on 17.12.2026.
//

import Foundation
import SwiftData

@Model
final class DailySummary {
    @Attribute(.unique) var day: Date // Start of day
    var focusMinutes: Int
    var sessionsCompleted: Int
    var habitsDone: Int
    var habitsScheduled: Int

    init(
        day: Date,
        focusMinutes: Int = 0,
        sessionsCompleted: Int = 0,
        habitsDone: Int = 0,
        habitsScheduled: Int = 0,
        calendar: Calendar = .current
    ) {
        self.day = calendar.startOfDay(for: day)
        self.focusMinutes = focusMinutes
        self.sessionsCompleted = sessionsCompleted
        self.habitsDone = habitsDone
        self.habitsScheduled = habitsScheduled
    }
}
