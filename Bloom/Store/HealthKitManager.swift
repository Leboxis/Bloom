import Foundation
import HealthKit

struct HealthOvulationSample: Sendable {
    let date: Date
    let method: OvulationMethod
}

enum HealthKitImportError: Error {
    case unavailable
    case noSamples
}

@MainActor
final class HealthKitManager {
    private let store = HKHealthStore()

    func readOvulationIndicators(since startDate: Date) async throws -> [HealthOvulationSample] {
        guard HKHealthStore.isHealthDataAvailable() else {
            throw HealthKitImportError.unavailable
        }

        var quantityTypes: [HKQuantityType] = []
        if let basalType = HKQuantityType.quantityType(forIdentifier: .basalBodyTemperature) {
            quantityTypes.append(basalType)
        }
        let wristIdentifier = HKQuantityTypeIdentifier(rawValue: "HKQuantityTypeIdentifierAppleWatchWristTemperature")
        if let wristType = HKQuantityType.quantityType(forIdentifier: wristIdentifier) {
            quantityTypes.append(wristType)
        }
        guard !quantityTypes.isEmpty else {
            throw HealthKitImportError.noSamples
        }

        let readTypes: Set<HKObjectType> = Set(quantityTypes.map { $0 as HKObjectType })
        try await store.requestAuthorization(toShare: [], read: readTypes)

        var result: [HealthOvulationSample] = []
        for type in quantityTypes {
            let samples = try await querySamples(type: type, since: startDate)
            let method: OvulationMethod = type.identifier == HKQuantityTypeIdentifier.basalBodyTemperature.rawValue
                ? .basalTemperature
                : .wristTemperature
            result.append(contentsOf: samples.compactMap { sample in
                guard let quantitySample = sample as? HKQuantitySample else { return nil }
                return HealthOvulationSample(date: quantitySample.startDate, method: method)
            })
        }

        guard !result.isEmpty else {
            throw HealthKitImportError.noSamples
        }
        return result
    }

    private func querySamples(type: HKQuantityType, since startDate: Date) async throws -> [HKSample] {
        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: nil,
            options: .strictStartDate
        )

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: type,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: nil
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: samples ?? [])
            }
            store.execute(query)
        }
    }
}
