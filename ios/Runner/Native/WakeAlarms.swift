import AppIntents
import CryptoKit
import Foundation
import SwiftUI

#if canImport(AlarmKit)
  import AlarmKit
#endif

/// Wake alarms through AlarmKit (iOS 26 and later). They ring in Silent mode and during a Focus.
enum WakeAlarms {
  private static let store = UserDefaults.standard
  static let checkDelay: TimeInterval = 5 * 60, maxRepeats = 2

  static var supported: Bool {
    if #available(iOS 26.0, *) { return true }
    return false
  }

  static var access: String {
    guard #available(iOS 26.0, *) else { return "unknown" }
    switch AlarmManager.shared.authorizationState {
    case .authorized: return "granted"
    case .denied: return "denied"
    default: return "unknown"
    }
  }

  static func request() async -> String {
    guard #available(iOS 26.0, *) else { return "unknown" }
    do {
      _ = try await AlarmManager.shared.requestAuthorization()
    } catch {
      NSLog("Alarm permission failed: \(error)")
    }
    return access
  }

  /// The same name always gives the same alarm.
  static func uuid(_ name: String) -> UUID {
    let h = Array(SHA256.hash(data: Data(name.utf8)))
    return UUID(
      uuid: (h[0], h[1], h[2], h[3], h[4], h[5], h[6], h[7], h[8], h[9], h[10], h[11], h[12], h[13], h[14], h[15]))
  }

  static var pendingCheck: Int? {
    let at = store.double(forKey: "wakeCheckAt")
    // An unanswered check from an earlier morning is over.
    return at > 0 && Date().timeIntervalSince1970 - at < 1800 ? Int(at * 1000) : nil
  }

  static func checkDone() {
    store.removeObject(forKey: "wakeCheckAt")
    store.removeObject(forKey: "wakeCheckCount")
    if #available(iOS 26.0, *) { try? AlarmManager.shared.cancel(id: uuid("wake-check")) }
  }

  static func replace(_ a: [String: Any]) async -> Bool {
    guard #available(iOS 26.0, *) else { return false }
    let manager = AlarmManager.shared
    let title = a["title"] as? String ?? "", check = a["wakeCheck"] as? Bool ?? false
    store.set(a["checkTitle"] as? String ?? title, forKey: "wakeCheckTitle")
    let open = uuid("wake-check")
    for alarm in (try? manager.alarms) ?? [] where alarm.id != open || !check { try? manager.cancel(id: alarm.id) }
    let wanted = a["alarms"] as? [[String: Any]] ?? []
    if wanted.isEmpty { return true }
    guard manager.authorizationState == .authorized else { return false }
    var ok = true
    for w in wanted {
      let minute = w["minute"] as? Int ?? 420
      let schedule: Alarm.Schedule
      if let at = w["at"] as? NSNumber {
        schedule = .fixed(DeviceChannel.date(at))
      } else {
        let days = (w["days"] as? [Int] ?? []).map(weekday)
        schedule = .relative(.init(time: .init(hour: minute / 60, minute: minute % 60), repeats: .weekly(days)))
      }
      ok = await add(uuid(w["id"] as? String ?? "wake"), schedule, title, check: check) && ok
    }
    return ok
  }

  @available(iOS 26.0, *)
  static func add(_ id: UUID, _ schedule: Alarm.Schedule, _ title: String, check: Bool) async -> Bool {
    let text = LocalizedStringResource(stringLiteral: title)
    let alert: AlarmPresentation.Alert
    if #available(iOS 26.1, *) {
      alert = .init(title: text)
    } else {
      alert = .init(title: text, stopButton: .init(text: "Stop", textColor: .white, systemImageName: "stop.circle"))
    }
    let attributes = AlarmAttributes<WakeInfo>(presentation: .init(alert: alert), metadata: WakeInfo(), tintColor: .orange)
    let config = AlarmManager.AlarmConfiguration<WakeInfo>.alarm(
      schedule: schedule, attributes: attributes, stopIntent: check ? StopWakeIntent(alarmID: id.uuidString) : nil)
    return (try? await AlarmManager.shared.schedule(id: id, configuration: config)) != nil
  }

  /// Stopping the alarm opens a short check. Unanswered, it rings again after five minutes, twice at most.
  @available(iOS 26.0, *)
  static func stoppedWithCheck(_ id: String) async {
    if let id = UUID(uuidString: id) { try? AlarmManager.shared.stop(id: id) }
    let count = id == uuid("wake-check").uuidString ? store.integer(forKey: "wakeCheckCount") + 1 : 0
    guard count < maxRepeats + 1 else { return checkDone() }
    store.set(count, forKey: "wakeCheckCount")
    store.set(Date().timeIntervalSince1970, forKey: "wakeCheckAt")
    guard count < maxRepeats else { return }
    _ = await add(
      uuid("wake-check"), .fixed(Date().addingTimeInterval(checkDelay)), store.string(forKey: "wakeCheckTitle") ?? "Apogee", check: true)
  }

  private static func weekday(_ iso: Int) -> Locale.Weekday {
    [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday][max(0, min(6, iso - 1))]
  }
}

@available(iOS 26.0, *)
struct WakeInfo: AlarmMetadata {}

@available(iOS 26.0, *)
struct StopWakeIntent: LiveActivityIntent {
  static var title: LocalizedStringResource = "Stop the alarm"
  static var openAppWhenRun = true
  static var isDiscoverable = false

  @Parameter(title: "Alarm") var alarmID: String

  init() { alarmID = "" }
  init(alarmID: String) { self.alarmID = alarmID }

  func perform() async throws -> some IntentResult {
    await WakeAlarms.stoppedWithCheck(alarmID)
    return .result()
  }
}
