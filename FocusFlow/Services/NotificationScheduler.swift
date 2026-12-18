//
//  NotificationScheduler.swift
//  FocusFlow
//
//  Created by Ceren Çiğdem GÜNEŞ on 17.12.2026.
//

import Foundation
import UserNotifications

final class NotificationScheduler {
    private let center: UNUserNotificationCenter
    let maxPending = 60 // DC-04

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    func requestPermission() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    func pendingCount() async -> Int {
        await center.pendingNotificationRequests().count
    }

    @discardableResult
    func scheduleAlert(
        id: String,
        at date: Date,
        title: String,
        body: String,
        soundEnabled: Bool = true
    ) async -> Bool {
        guard await authorizationStatus() == .authorized else { return false }
        center.removePendingNotificationRequests(withIdentifiers: [id])

        guard await pendingCount() < maxPending else { return false }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        if soundEnabled { content.sound = .default }

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

        do {
            try await center.add(request)
            return true
        } catch {
            return false
        }
    }

    @discardableResult
    func scheduleWeekly(
        id: String,
        weekday: Int,
        hour: Int,
        minute: Int,
        title: String,
        body: String = "Time for your habit!",
        soundEnabled: Bool = true
    ) async -> Bool {
        guard await authorizationStatus() == .authorized else { return false }
        center.removePendingNotificationRequests(withIdentifiers: [id])

        guard await pendingCount() < maxPending else { return false }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        if soundEnabled { content.sound = .default }

        var components = DateComponents()
        components.weekday = weekday
        components.hour = hour
        components.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

        do {
            try await center.add(request)
            return true
        } catch {
            return false
        }
    }

    func cancelAlert(id: String) {
        center.removePendingNotificationRequests(withIdentifiers: [id])
    }

    func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }
}
