import Foundation
import LocalAuthentication
import Observation
import SwiftUI

@MainActor
@Observable
final class CycleStore {
    var settings: CycleSettings
    var records: [String: DayRecord]
    var trackingStartDate: Date
    var isUnlocked: Bool
    var lastAuthError: String?

    let engine: CycleEngine
    private let storageURL: URL

    init(calendar: Calendar = .current) {
        let engine = CycleEngine(calendar: calendar)
        let storageURL = Self.resolveStorageURL()
        self.engine = engine
        self.storageURL = storageURL

        let shouldPersistInitialSeed: Bool
        let initialSettings: CycleSettings

        if let loaded = Self.loadPayload(from: storageURL) {
            initialSettings = loaded.settings
            self.settings = loaded.settings
            self.records = loaded.records
            self.trackingStartDate = loaded.trackingStartDate
            shouldPersistInitialSeed = false
        } else {
            let defaults = CycleSettings.defaultSettings(calendar: calendar)
            initialSettings = defaults
            self.settings = defaults
            self.trackingStartDate = defaults.lastPeriodStartDate
            self.records = Self.seedInitialRecords(settings: defaults, engine: engine)
            shouldPersistInitialSeed = true
        }

        // Start unlocked if Face ID is disabled; otherwise AppLockGateView prompts Face ID
        self.isUnlocked = !initialSettings.faceIDEnabled

        if shouldPersistInitialSeed {
            self.save()
        }
    }

    // MARK: - Derived Snapshots

    var language: AppLanguage {
        AppLanguage.from(name: settings.languageName)
    }

    var today: Date {
        engine.startOfDay(Date())
    }

    var currentStatus: CycleStatusSnapshot {
        engine.status(for: today, settings: settings, records: records)
    }

    func analytics(for range: AnalyticsTimeRange) -> AnalyticsSnapshot {
        engine.analytics(
            for: range,
            referenceDate: today,
            settings: settings,
            records: records,
            trackingStartDate: trackingStartDate
        )
    }

    func record(for date: Date) -> DayRecord {
        let key = engine.dayKey(for: date)
        return records[key] ?? DayRecord(id: key)
    }

    // MARK: - Logging Actions

    func logPeriod(on date: Date = Date(), flow: FlowIntensity, notes: String) {
        let key = engine.dayKey(for: date)
        var current = records[key] ?? DayRecord(id: key)
        current.period = PeriodEntry(flow: flow, notes: notes.trimmingCharacters(in: .whitespacesAndNewlines))
        records[key] = current
        let day = engine.startOfDay(date)
        if day < trackingStartDate {
            trackingStartDate = day
        }
        if day <= today,
           let latestPeriodStart = engine.extractPeriodClusters(from: records, referenceDate: today).last?.start,
           latestPeriodStart > settings.lastPeriodStartDate {
            settings.lastPeriodStartDate = latestPeriodStart
        }
        HapticManager.notification(.success, enabled: settings.hapticsEnabled)
        save()
    }

    /// Logs a complete past or current period episode (used for recording 3–12 months of history).
    func logPeriodRange(startDate: Date, duration: Int, flow: FlowIntensity = .medium) {
        let start = engine.startOfDay(startDate)
        let clampedDuration = max(1, min(14, duration))
        for offset in 0..<clampedDuration {
            if let date = engine.calendar.date(byAdding: .day, value: offset, to: start) {
                let key = engine.dayKey(for: date)
                var current = records[key] ?? DayRecord(id: key)
                current.period = PeriodEntry(flow: flow, notes: current.period?.notes ?? "", loggedAt: date)
                records[key] = current
            }
        }
        if start < trackingStartDate {
            trackingStartDate = start
        }
        if start <= today && start > settings.lastPeriodStartDate {
            settings.lastPeriodStartDate = start
        }
        HapticManager.notification(.success, enabled: settings.hapticsEnabled)
        save()
    }

    func clearPeriod(on date: Date) {
        let key = engine.dayKey(for: date)
        guard var current = records[key] else { return }
        current.period = nil
        records[key] = current.hasAnyLog ? current : nil
        save()
    }

    func logIntimacy(on date: Date = Date(), protection: IntimacyProtection, experiencedPain: Bool, notes: String) {
        let key = engine.dayKey(for: date)
        var current = records[key] ?? DayRecord(id: key)
        current.intimacy = IntimacyEntry(
            protection: protection,
            experiencedPain: experiencedPain,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        records[key] = current
        HapticManager.notification(.success, enabled: settings.hapticsEnabled)
        save()
    }

    func logSymptoms(on date: Date = Date(), symptoms: [SymptomType], notes: String) {
        let key = engine.dayKey(for: date)
        var current = records[key] ?? DayRecord(id: key)
        current.symptoms = SymptomEntry(
            symptoms: symptoms,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        records[key] = current
        HapticManager.notification(.success, enabled: settings.hapticsEnabled)
        save()
    }

    func logNote(on date: Date = Date(), text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let key = engine.dayKey(for: date)
        var current = records[key] ?? DayRecord(id: key)
        current.notes.append(NoteEntry(text: trimmed))
        records[key] = current
        HapticManager.notification(.success, enabled: settings.hapticsEnabled)
        save()
    }

    // MARK: - Settings Mutations

    func updateCycleOptions(lastPeriodStart: Date, periodDuration: Int, cycleLength: Int) {
        settings.lastPeriodStartDate = engine.startOfDay(lastPeriodStart)
        settings.periodDuration = max(2, min(14, periodDuration))
        settings.cycleLength = max(21, min(45, cycleLength))
        HapticManager.notification(.success, enabled: settings.hapticsEnabled)
        save()
    }

    func toggleFaceID(_ enabled: Bool) {
        settings.faceIDEnabled = enabled
        if !enabled {
            isUnlocked = true
        }
        HapticManager.selection(enabled: settings.hapticsEnabled)
        save()
    }

    func authenticateWithBiometrics() async {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            do {
                let success = try await context.evaluatePolicy(
                    .deviceOwnerAuthenticationWithBiometrics,
                    localizedReason: "Unlock Bloom to view your private cycle data."
                )
                isUnlocked = success
                lastAuthError = success ? nil : "Authentication failed."
            } catch {
                lastAuthError = error.localizedDescription
            }
        } else if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            do {
                let success = try await context.evaluatePolicy(
                    .deviceOwnerAuthentication,
                    localizedReason: "Unlock Bloom to view your private cycle data."
                )
                isUnlocked = success
                lastAuthError = success ? nil : "Authentication failed."
            } catch {
                lastAuthError = error.localizedDescription
            }
        } else {
            // Simulator / device without biometrics configured
            isUnlocked = true
            lastAuthError = nil
        }
    }

    // MARK: - Backup, Reset & Persistence

    func exportJSONString() -> String {
        let payload = BloomPersistencePayload(
            settings: settings,
            records: records,
            trackingStartDate: trackingStartDate
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(payload),
              let string = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return string
    }

    func importJSONString(_ json: String) throws {
        guard let data = json.data(using: .utf8) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let payload = try decoder.decode(BloomPersistencePayload.self, from: data)
        self.settings = payload.settings
        self.records = payload.records
        self.trackingStartDate = payload.trackingStartDate
        save()
    }

    func resetAllData() {
        let fresh = CycleSettings.defaultSettings(calendar: engine.calendar)
        self.settings = fresh
        self.records = [:]
        self.trackingStartDate = engine.startOfDay(Date())
        HapticManager.notification(.warning, enabled: fresh.hapticsEnabled)
        save()
    }

    func save() {
        let payload = BloomPersistencePayload(
            settings: settings,
            records: records,
            trackingStartDate: trackingStartDate
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        do {
            let folder = storageURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let data = try encoder.encode(payload)
            try data.write(to: storageURL, options: [.atomic, .completeFileProtection])
        } catch {
            // Keep failure visible in debug builds rather than silently swallowing
            assertionFailure("Failed to persist Bloom data locally: \(error)")
        }
    }

    private static func resolveStorageURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("Bloom", isDirectory: true)
            .appendingPathComponent("Bloom_data.json")
    }

    private static func loadPayload(from url: URL) -> BloomPersistencePayload? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(BloomPersistencePayload.self, from: data)
    }

    /// Seeds 6 logged Medium period days starting at `lastPeriodStartDate` (matching the spec's initial state).
    private static func seedInitialRecords(settings: CycleSettings, engine: CycleEngine) -> [String: DayRecord] {
        var result: [String: DayRecord] = [:]
        for offset in 0..<settings.periodDuration {
            if let date = engine.calendar.date(byAdding: .day, value: offset, to: settings.lastPeriodStartDate) {
                let key = engine.dayKey(for: date)
                result[key] = DayRecord(
                    id: key,
                    period: PeriodEntry(flow: .medium, notes: "", loggedAt: date)
                )
            }
        }
        return result
    }
}
