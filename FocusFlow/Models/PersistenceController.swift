//
//  PersistenceController.swift
//  FocusFlow
//
//  Created by Ceren Çiğdem GÜNEŞ on 17.12.2026.
//

import Foundation
import Combine
import SwiftData

@MainActor
final class PersistenceController: ObservableObject {
    let container: ModelContainer
    let mainContext: ModelContext
    @Published var didRecoverFromCorruptedStore = false

    init(inMemory: Bool = false) {
        let schema = Schema([
            FocusSession.self,
            Habit.self,
            HabitLog.self,
            DailySummary.self
        ])

        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            allowsSave: true
        )

        do {
            let container = try ModelContainer(for: schema, configurations: [config])
            self.container = container
            self.mainContext = container.mainContext
            self.mainContext.autosaveEnabled = false
        } catch {
            // FT-01: Move damaged store to backup and create a fresh one
            if !inMemory {
                Self.backupDamagedStore(at: config.url)
            }
            do {
                let fallbackContainer = try ModelContainer(for: schema, configurations: [config])
                self.container = fallbackContainer
                self.mainContext = fallbackContainer.mainContext
                self.mainContext.autosaveEnabled = false
                self.didRecoverFromCorruptedStore = true
            } catch {
                fatalError("Unrecoverable SwiftData error: \(error)")
            }
        }
    }

    private static func backupDamagedStore(at url: URL) {
        let backupURL = url.deletingPathExtension().appendingPathExtension("backup-\(Int(Date().timeIntervalSince1970)).store")
        try? FileManager.default.moveItem(at: url, to: backupURL)
    }

    func insert<T: PersistentModel>(_ object: T) throws {
        mainContext.insert(object)
        try mainContext.save()
    }

    func delete<T: PersistentModel>(_ object: T) throws {
        mainContext.delete(object)
        try mainContext.save()
    }

    func fetch<T: PersistentModel>(_ descriptor: FetchDescriptor<T>) throws -> [T] {
        try mainContext.fetch(descriptor)
    }

    func save() throws {
        if mainContext.hasChanges {
            try mainContext.save()
        }
    }

    /// P3: Background operation using a separate ModelContext
    func performBackground(_ work: @escaping @Sendable (ModelContext) throws -> Void) async throws {
        let container = self.container
        try await Task.detached(priority: .userInitiated) {
            let bgContext = ModelContext(container)
            bgContext.autosaveEnabled = false
            try work(bgContext)
            if bgContext.hasChanges {
                try bgContext.save()
            }
        }.value
    }

    func deleteAll() async throws {
        try await performBackground { context in
            try context.delete(model: FocusSession.self)
            try context.delete(model: HabitLog.self)
            try context.delete(model: Habit.self)
            try context.delete(model: DailySummary.self)
        }
        try? mainContext.save()
    }
}
