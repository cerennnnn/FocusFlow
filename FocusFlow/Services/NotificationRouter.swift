//
//  NotificationRouter.swift
//  FocusFlow
//
//  Created by Ceren Çiğdem GÜNEŞ on 17.12.2026.
//

import Foundation
import Combine
import UserNotifications

enum AppRoute: Equatable {
    case timer
    case habits(day: Date)
}

final class NotificationRouter: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    @Published var selectedRoute: AppRoute?

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let id = response.notification.request.identifier
        await MainActor.run {
            if id.hasPrefix("session-") {
                self.selectedRoute = .timer
            } else if id.hasPrefix("habit-") {
                self.selectedRoute = .habits(day: Date())
            }
        }
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
