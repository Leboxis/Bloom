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
    var preferences: UserPreferences
    var isUnlocked: Bool
    var lastAuthError: String?
    var lastHealthKitError: String?
    var lastHealthKitImportCount: Int?

    let engine: CycleEngine
    private let storageURL: URL
    private let healthKitManager = HealthKitManager()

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
            self.preferences = loaded.preferences ?? .default
            shouldPersistInitialSeed = false
        } else {
            let defaults = CycleSettings.defaultSettings(calendar: calendar)
            initialSettings = defaults
            self.settings = defaults
            self.trackingStartDate = defaults.lastPeriodStartDate
            self.records = Self.seedInitialRecords(settings: defaults, engine: engine)
            self.preferences = .default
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
        let language = AppLanguage.from(name: settings.languageName)
        if preferences.neutralLanguageEnabled && language == .fr {
            return .frInclusive
        }
        return language
    }

    var today: Date {
        engine.startOfDay(Date())
    }

    var predictionsEnabled: Bool {
        preferences.hormoneContext.supportsOvulationPrediction
    }

    var currentStatus: CycleStatusSnapshot {
        engine.status(
            for: today,
            settings: settings,
            records: records,
            predictionsEnabled: predictionsEnabled
        )
    }

    var symptomInsight: SymptomInsight? {
        guard predictionsEnabled else { return nil }
        let startDate = preferences.prospectiveSymptomTrackingEnabled
            ? preferences.prospectiveSymptomTrackingStartDate
            : nil
        if preferences.prospectiveSymptomTrackingEnabled && startDate == nil {
            return nil
        }
        return engine.symptomInsight(
            settings: settings,
            records: records,
            referenceDate: today,
            predictionsEnabled: predictionsEnabled,
            symptomStartDate: startDate
        )
    }

    func analytics(for range: AnalyticsTimeRange) -> AnalyticsSnapshot {
        engine.analytics(
            for: range,
            referenceDate: today,
            settings: settings,
            records: records,
            trackingStartDate: trackingStartDate,
            predictionsEnabled: predictionsEnabled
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
        if engine.startOfDay(date) == engine.startOfDay(settings.lastPeriodStartDate),
           let latestPeriodStart = engine.extractPeriodClusters(from: records, referenceDate: today).last?.start {
            settings.lastPeriodStartDate = latestPeriodStart
        }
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

    func logOvulation(on date: Date = Date(), method: OvulationMethod, notes: String = "") {
        let key = engine.dayKey(for: date)
        var current = records[key] ?? DayRecord(id: key)
        current.ovulation = OvulationEntry(
            method: method,
            loggedAt: date,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        records[key] = current
        let day = engine.startOfDay(date)
        if day < trackingStartDate {
            trackingStartDate = day
        }
        HapticManager.notification(.success, enabled: settings.hapticsEnabled)
        save()
    }

    func clearOvulation(on date: Date) {
        let key = engine.dayKey(for: date)
        guard var current = records[key] else { return }
        current.ovulation = nil
        records[key] = current.hasAnyLog ? current : nil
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
        lastAuthError = nil
        let context = LAContext()
        var error: NSError?

        let policy: LAPolicy?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            policy = .deviceOwnerAuthenticationWithBiometrics
        } else if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            policy = .deviceOwnerAuthentication
        } else {
            policy = nil
        }

        guard let policy else {
            // Simulator / device without biometrics configured
            isUnlocked = true
            lastAuthError = nil
            return
        }

        do {
            let success = try await context.evaluatePolicy(
                policy,
                localizedReason: "Unlock Bloom to view your private cycle data."
            )
            isUnlocked = success
            lastAuthError = success ? nil : "Authentication failed."
        } catch let laError as LAError {
            switch laError.code {
            case .notInteractive, .userCancel, .appCancel, .systemCancel:
                lastAuthError = nil
            default:
                lastAuthError = laError.localizedDescription
            }
        } catch {
            lastAuthError = error.localizedDescription
        }
    }

    func importHealthKitData() async {
        lastHealthKitError = nil
        lastHealthKitImportCount = nil

        do {
            let startDate = engine.calendar.date(byAdding: .month, value: -12, to: today) ?? today
            let samples = try await healthKitManager.readOvulationIndicators(since: startDate)
            var addedCount = 0

            for sample in samples {
                let day = engine.startOfDay(sample.date)
                guard day <= today else { continue }
                let key = engine.dayKey(for: day)
                var current = records[key] ?? DayRecord(id: key)
                guard current.ovulation == nil else { continue }
                current.ovulation = OvulationEntry(method: sample.method, loggedAt: sample.date)
                records[key] = current
                addedCount += 1
            }

            preferences.healthKitImportEnabled = true
            lastHealthKitImportCount = addedCount
            save()
        } catch let error as HealthKitImportError {
            switch error {
            case .unavailable:
                lastHealthKitError = L10n.t(
                    "Health is unavailable on this device.",
                    fr: "Santé n’est pas disponible sur cet appareil.",
                    lang: language
                )
            case .noSamples:
                lastHealthKitError = L10n.t(
                    "No compatible temperature found in the last 12 months.",
                    fr: "Aucune température compatible trouvée sur les 12 derniers mois.",
                    lang: language
                )
            }
        } catch {
            lastHealthKitError = error.localizedDescription
        }
    }

    // MARK: - Backup, Reset & Persistence

    func exportJSONString() -> String {
        let payload = BloomPersistencePayload(
            settings: settings,
            records: records,
            trackingStartDate: trackingStartDate,
            preferences: preferences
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
        self.preferences = payload.preferences ?? .default
        save()
    }

    func resetAllData() {
        let fresh = CycleSettings.defaultSettings(calendar: engine.calendar)
        self.settings = fresh
        self.records = [:]
        self.trackingStartDate = engine.startOfDay(Date())
        self.preferences = .default
        self.lastHealthKitError = nil
        self.lastHealthKitImportCount = nil
        HapticManager.notification(.warning, enabled: fresh.hapticsEnabled)
        save()
    }

    func save() {
        let payload = BloomPersistencePayload(
            settings: settings,
            records: records,
            trackingStartDate: trackingStartDate,
            preferences: preferences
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
