import Foundation
import HealthKit

/// Reads sleep, workouts and steps. Apogee never writes to Health.
final class HealthReader {
  static let shared = HealthReader()
  static var available: Bool { HKHealthStore.isHealthDataAvailable() }
  private let store = HKHealthStore()
  private let sleepType = HKCategoryType(.sleepAnalysis), stepType = HKQuantityType(.stepCount)

  func request() async -> Bool {
    guard Self.available else { return false }
    do {
      try await store.requestAuthorization(toShare: [], read: [sleepType, stepType, HKObjectType.workoutType()])
      return true
    } catch { return false }
  }

  private func samples<T: HKSample>(_ type: HKSampleType, since: Date) async -> [T] {
    await withCheckedContinuation { done in
      let p = HKQuery.predicateForSamples(withStart: since, end: nil)
      let order = [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)]
      store.execute(
        HKSampleQuery(sampleType: type, predicate: p, limit: 5000, sortDescriptors: order) { _, found, _ in
          done.resume(returning: found as? [T] ?? [])
        })
    }
  }

  /// Joins stages into nights. Two sources for the same minutes count once. A gap above two hours starts a new sleep.
  func sleep(since: Date) async -> [[String: Any]] {
    let asleep = Set(HKCategoryValueSleepAnalysis.allAsleepValues.map(\.rawValue))
    let parts: [HKCategorySample] = await samples(sleepType, since: since).filter { asleep.contains($0.value) }
    var nights: [(id: String, from: Date, to: Date, seconds: TimeInterval)] = []
    for s in parts {
      if var n = nights.last, s.startDate.timeIntervalSince(n.to) < 7200 {
        n.seconds += max(0, s.endDate.timeIntervalSince(max(s.startDate, n.to)))
        n.to = max(n.to, s.endDate)
        nights[nights.count - 1] = n
      } else {
        nights.append((s.uuid.uuidString, s.startDate, s.endDate, s.endDate.timeIntervalSince(s.startDate)))
      }
    }
    return nights.map { ["externalId": $0.id, "bedAt": $0.from.ms, "wakeAt": $0.to.ms, "asleepMin": Int($0.seconds / 60)] }
  }

  func workouts(since: Date) async -> [[String: Any]] {
    let all: [HKWorkout] = await samples(.workoutType(), since: since)
    return all.map { ["externalId": $0.uuid.uuidString, "startedAt": $0.startDate.ms, "endedAt": $0.endDate.ms, "kind": Self.kind($0.workoutActivityType)] }
  }

  func steps(since: Date) async -> Int? {
    await withCheckedContinuation { done in
      let p = HKQuery.predicateForSamples(withStart: since, end: nil, options: .strictStartDate)
      store.execute(
        HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: p, options: .cumulativeSum) { _, s, _ in
          done.resume(returning: s?.sumQuantity().map { Int($0.doubleValue(for: .count())) })
        })
    }
  }

  private static func kind(_ t: HKWorkoutActivityType) -> String {
    switch t {
    case .running: return "run"
    case .walking, .hiking: return "walk"
    case .cycling: return "ride"
    case .swimming: return "swim"
    case .traditionalStrengthTraining, .functionalStrengthTraining, .coreTraining: return "strength"
    case .yoga, .pilates, .flexibility, .mindAndBody: return "yoga"
    case .soccer, .basketball, .tennis, .volleyball, .badminton, .handball, .rugby, .hockey, .baseball, .tableTennis: return "team"
    default: return "workout"
    }
  }
}
