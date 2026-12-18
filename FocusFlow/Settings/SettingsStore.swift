//
//  SettingsStore.swift
//  FocusFlow
//
//  Created by Ceren Çiğdem GÜNEŞ on 17.12.2026.
//

import Foundation
import Combine

enum SettingKey: String {
    case focusMinutes = "focus_minutes"
    case shortBreakMinutes = "short_break_minutes"
    case longBreakMinutes = "long_break_minutes"
    case sessionsBeforeLong = "sessions_before_long"
    case dailyGoalMinutes = "daily_goal_minutes"
    case autoStartBreaks = "auto_start_breaks"
    case autoStartFocus = "auto_start_focus"
    case soundOn = "sound_on"
    case hapticsOn = "haptics_on"
    case notificationsOn = "notifications_on"
    case onboardingDone = "onboarding_done"
    case lastEvaluatedDay = "last_evaluated_day"
}

final class SettingsStore: ObservableObject {
    private let defaults: UserDefaults

    static let allowedRanges: [SettingKey: ClosedRange<Int>] = [
        .focusMinutes: 5...90,
        .shortBreakMinutes: 1...30,
        .longBreakMinutes: 5...60,
        .sessionsBeforeLong: 2...8,
        .dailyGoalMinutes: 15...600
    ]

    @Published var focusMinutes: Int { didSet { defaults.set(focusMinutes, forKey: SettingKey.focusMinutes.rawValue) } }
    @Published var shortBreakMinutes: Int { didSet { defaults.set(shortBreakMinutes, forKey: SettingKey.shortBreakMinutes.rawValue) } }
    @Published var longBreakMinutes: Int { didSet { defaults.set(longBreakMinutes, forKey: SettingKey.longBreakMinutes.rawValue) } }
    @Published var sessionsBeforeLong: Int { didSet { defaults.set(sessionsBeforeLong, forKey: SettingKey.sessionsBeforeLong.rawValue) } }
    @Published var dailyGoalMinutes: Int { didSet { defaults.set(dailyGoalMinutes, forKey: SettingKey.dailyGoalMinutes.rawValue) } }

    @Published var autoStartBreaks: Bool { didSet { defaults.set(autoStartBreaks, forKey: SettingKey.autoStartBreaks.rawValue) } }
    @Published var autoStartFocus: Bool { didSet { defaults.set(autoStartFocus, forKey: SettingKey.autoStartFocus.rawValue) } }
    @Published var soundOn: Bool { didSet { defaults.set(soundOn, forKey: SettingKey.soundOn.rawValue) } }
    @Published var hapticsOn: Bool { didSet { defaults.set(hapticsOn, forKey: SettingKey.hapticsOn.rawValue) } }
    @Published var notificationsOn: Bool { didSet { defaults.set(notificationsOn, forKey: SettingKey.notificationsOn.rawValue) } }
    @Published var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: SettingKey.onboardingDone.rawValue) } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            SettingKey.focusMinutes.rawValue: 25,
            SettingKey.shortBreakMinutes.rawValue: 5,
            SettingKey.longBreakMinutes.rawValue: 15,
            SettingKey.sessionsBeforeLong.rawValue: 4,
            SettingKey.dailyGoalMinutes.rawValue: 100,
            SettingKey.autoStartBreaks.rawValue: false,
            SettingKey.autoStartFocus.rawValue: false,
            SettingKey.soundOn.rawValue: true,
            SettingKey.hapticsOn.rawValue: true,
            SettingKey.notificationsOn.rawValue: true,
            SettingKey.onboardingDone.rawValue: false
        ])

        self.focusMinutes = defaults.integer(forKey: SettingKey.focusMinutes.rawValue)
        self.shortBreakMinutes = defaults.integer(forKey: SettingKey.shortBreakMinutes.rawValue)
        self.longBreakMinutes = defaults.integer(forKey: SettingKey.longBreakMinutes.rawValue)
        self.sessionsBeforeLong = defaults.integer(forKey: SettingKey.sessionsBeforeLong.rawValue)
        self.dailyGoalMinutes = defaults.integer(forKey: SettingKey.dailyGoalMinutes.rawValue)
        self.autoStartBreaks = defaults.bool(forKey: SettingKey.autoStartBreaks.rawValue)
        self.autoStartFocus = defaults.bool(forKey: SettingKey.autoStartFocus.rawValue)
        self.soundOn = defaults.bool(forKey: SettingKey.soundOn.rawValue)
        self.hapticsOn = defaults.bool(forKey: SettingKey.hapticsOn.rawValue)
        self.notificationsOn = defaults.bool(forKey: SettingKey.notificationsOn.rawValue)
        self.onboardingDone = defaults.bool(forKey: SettingKey.onboardingDone.rawValue)
    }

    @discardableResult
    func update(key: SettingKey, value: Int) -> Bool {
        guard let range = Self.allowedRanges[key], range.contains(value) else { return false }
        switch key {
        case .focusMinutes: focusMinutes = value
        case .shortBreakMinutes: shortBreakMinutes = value
        case .longBreakMinutes: longBreakMinutes = value
        case .sessionsBeforeLong: sessionsBeforeLong = value
        case .dailyGoalMinutes: dailyGoalMinutes = value
        default: return false
        }
        return true
    }

    func restoreDefaults() {
        focusMinutes = 25
        shortBreakMinutes = 5
        longBreakMinutes = 15
        sessionsBeforeLong = 4
        dailyGoalMinutes = 100
        autoStartBreaks = false
        autoStartFocus = false
        soundOn = true
        hapticsOn = true
        notificationsOn = true
        onboardingDone = false
        defaults.removeObject(forKey: SettingKey.lastEvaluatedDay.rawValue)
    }
}
