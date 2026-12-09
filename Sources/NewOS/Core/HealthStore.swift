import Foundation
import HealthKit
import Combine

struct HealthDay: Identifiable, Equatable {
    var id: Date { date }
    let date: Date
    let steps: Int
}

/// Reads today's steps, walking distance and latest heart rate from HealthKit.
final class HealthStore: ObservableObject {
    @Published var steps = 0
    @Published var distance = 0.0
    @Published var heartRate: Double?
    @Published var weekly: [HealthDay] = []
    @Published var authorized = false
    @Published var error: String?

    private let store = HKHealthStore()

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    func request() {
        guard isAvailable else {
            error = "Health data is not available on this device."
            return
        }
        guard let stepType = HKObjectType.quantityType(forIdentifier: .stepCount),
              let distanceType = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning),
              let heartType = HKObjectType.quantityType(forIdentifier: .heartRate) else {
            error = "Health data is not available on this device."
            return
        }

        let read: Set<HKObjectType> = [stepType, distanceType, heartType]
        store.requestAuthorization(toShare: [], read: read) { [weak self] success, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.authorized = success
                if let error = error {
                    self.error = error.localizedDescription
                }
                self.load()
            }
        }
    }

    func load() {
        guard isAvailable else { return }
        loadSteps()
        loadDistance()
        loadHeartRate()
        loadWeekly()
    }

    private func loadSteps() {
        guard let type = HKObjectType.quantityType(forIdentifier: .stepCount) else { return }
        let start = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)
        let query = HKStatisticsQuery(quantityType: type,
                                      quantitySamplePredicate: predicate,
                                      options: .cumulativeSum) { [weak self] _, result, _ in
            let value = result?.sumQuantity()?.doubleValue(for: .count()) ?? 0
            DispatchQueue.main.async { self?.steps = Int(value) }
        }
        store.execute(query)
    }

    private func loadDistance() {
        guard let type = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning) else { return }
        let start = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)
        let query = HKStatisticsQuery(quantityType: type,
                                      quantitySamplePredicate: predicate,
                                      options: .cumulativeSum) { [weak self] _, result, _ in
            let value = result?.sumQuantity()?.doubleValue(for: .meter()) ?? 0
            DispatchQueue.main.async { self?.distance = value }
        }
        store.execute(query)
    }

    private func loadHeartRate() {
        guard let type = HKObjectType.quantityType(forIdentifier: .heartRate) else { return }
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let query = HKSampleQuery(sampleType: type,
                                  predicate: nil,
                                  limit: 1,
                                  sortDescriptors: [sort]) { [weak self] _, samples, _ in
            let value = (samples?.first as? HKQuantitySample)?
                .quantity.doubleValue(for: HKUnit(from: "count/min"))
            DispatchQueue.main.async { self?.heartRate = value }
        }
        store.execute(query)
    }

    private func loadWeekly() {
        guard let type = HKObjectType.quantityType(forIdentifier: .stepCount) else { return }
        let calendar = Calendar.current
        let end = Date()
        guard let start = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: end)) else { return }
        let query = HKStatisticsCollectionQuery(quantityType: type,
                                                quantitySamplePredicate: nil,
                                                options: .cumulativeSum,
                                                anchorDate: start,
                                                intervalComponents: DateComponents(day: 1))
        query.initialResultsHandler = { [weak self] _, results, _ in
            var days: [HealthDay] = []
            results?.enumerateStatistics(from: start, to: end) { statistics, _ in
                let value = statistics.sumQuantity()?.doubleValue(for: .count()) ?? 0
                days.append(HealthDay(date: statistics.startDate, steps: Int(value)))
            }
            DispatchQueue.main.async { self?.weekly = days }
        }
        store.execute(query)
    }
}
