//
//  FocusSession.swift
//  FocusFlow
//
//  Created by Ceren Çiğdem GÜNEŞ on 17.12.2026.
//

import Foundation
import SwiftData

enum SessionType: String, Codable, CaseIterable {
    case focus
    case shortBreak
    case longBreak
}

@Model
final class FocusSession {
    @Attribute(.unique) var sessionId: UUID
    var sessionTypeRaw: String
    var label: String?
    var plannedDuration: Int   // seconds
    var elapsedTime: Int       // seconds
    var isCompleted: Bool
    var startedAt: Date
    var endedAt: Date

    var sessionType: SessionType {
        get { SessionType(rawValue: sessionTypeRaw) ?? .focus }
        set { sessionTypeRaw = newValue.rawValue }
    }

    init(
        sessionId: UUID = UUID(),
        sessionType: SessionType,
        label: String? = nil,
        plannedDuration: Int,
        elapsedTime: Int,
        isCompleted: Bool,
        startedAt: Date,
        endedAt: Date
    ) {
        self.sessionId = sessionId
        self.sessionTypeRaw = sessionType.rawValue
        self.label = label.map { String($0.prefix(40)) }
        self.plannedDuration = plannedDuration
        self.elapsedTime = elapsedTime
        self.isCompleted = isCompleted
        self.startedAt = startedAt
        self.endedAt = endedAt
    }
}
