// Used by the app (Full) and by all four Screen Time extensions.
import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings
import UserNotifications

/// What the app asks for. Written as JSON by the Dart side, including every text, so extensions need no catalogue.
struct ScreenPlan: Codable {
  struct Group: Codable {
    var id: String
    var name: String
    var limitMin: Int?
    var shield: Bool
  }
  struct Period: Codable {
    var id: String
    var title: String
    var startMin: Int
    var endMin: Int
    /// ISO weekdays on which the period starts.
    var days: [Int]
  }
  var dayStartMin = 240
  var notify = false
  var ladder: [Int] = []
  var groups: [Group] = []
  var periods: [Period] = []
  var focusUntil: Double?
  var texts: [String: String] = [:]
}

/// What is blocked right now. Every entry carries its own end, so nothing can stay blocked by accident.
struct ScreenState: Codable {
  var limits: [String: Double] = [:]
  var periods: [String: Double] = [:]
  var focus: Double?
  var passes: [String: Double] = [:]
  var told: [String] = []
  var registered: [String: String] = [:]
  var registeredAt: [String: Double] = [:]
  var base: [String: Int] = [:]
  var pendingPass: String?
  var pendingAt: Double = 0

  mutating func dropExpired(_ now: Double = nowMs()) {
    limits = limits.filter { $0.value > now }
    periods = periods.filter { $0.value > now }
    passes = passes.filter { $0.value > now }
    if let f = focus, f <= now { focus = nil }
  }
}

func nowMs() -> Double { (Date().timeIntervalSince1970 * 1000).rounded() }

enum ScreenShared {
  static let group = Bundle.main.object(forInfoDictionaryKey: "ApogeeGroup") as? String ?? ""
  static let defaults = UserDefaults(suiteName: group)
  static let store = ManagedSettingsStore(named: .init("apogee"))
  static var folder: URL? { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) }
  static var samplesFile: URL? { folder?.appendingPathComponent("samples.jsonl") }

  private static func read<T: Decodable>(_ key: String, _ type: T.Type) -> T? {
    defaults?.data(forKey: key).flatMap { try? JSONDecoder().decode(type, from: $0) }
  }
  private static func write<T: Encodable>(_ key: String, _ value: T) {
    defaults?.set(try? JSONEncoder().encode(value), forKey: key)
  }

  static var plan: ScreenPlan {
    get { read("plan", ScreenPlan.self) ?? ScreenPlan() }
    set { write("plan", newValue) }
  }
  static var state: ScreenState { read("state", ScreenState.self) ?? ScreenState() }

  /// The app and its extensions are separate processes, so changes to the state are serialised with a file lock.
  @discardableResult
  static func change<T>(_ body: (inout ScreenState) -> T) -> T {
    let fd = folder.map { open($0.appendingPathComponent("state.lock").path, O_CREAT | O_RDWR, 0o600) } ?? -1
    if fd >= 0 { flock(fd, LOCK_EX) }
    defer { if fd >= 0 { flock(fd, LOCK_UN); close(fd) } }
    var s = state
    s.dropExpired()
    let out = body(&s)
    write("state", s)
    return out
  }

  static func selection(_ id: String) -> FamilyActivitySelection? { read("selection.\(id)", FamilyActivitySelection.self) }
  /// Changes only when the user chooses again. The selection itself is a set and encodes in a different order every time.
  static func mark(_ id: String) -> String { defaults?.string(forKey: "mark.\(id)") ?? "" }
  static func setSelection(_ id: String, _ s: FamilyActivitySelection?) {
    if s != nil { defaults?.set(UUID().uuidString, forKey: "mark.\(id)") } else { defaults?.removeObject(forKey: "mark.\(id)") }
    if let s { write("selection.\(id)", s) } else { defaults?.removeObject(forKey: "selection.\(id)") }
  }

  /// Applies exactly what the state says. Groups on a pass stay open.
  static func applyShields() {
    let s = change { $0 }
    let all = plan.groups.map(\.id)
    var blocked = Set(s.limits.keys)
    if s.focus != nil || !s.periods.isEmpty { blocked.formUnion(all) }
    blocked.subtract(s.passes.keys)
    var apps = Set<ApplicationToken>(), kinds = Set<ActivityCategoryToken>(), sites = Set<WebDomainToken>()
    for id in blocked {
      guard let x = selection(id) else { continue }
      apps.formUnion(x.applicationTokens)
      kinds.formUnion(x.categoryTokens)
      sites.formUnion(x.webDomainTokens)
    }
    guard !(apps.isEmpty && kinds.isEmpty && sites.isEmpty) else {
      store.clearAllSettings()
      return
    }
    store.shield.applications = apps.isEmpty ? nil : apps
    store.shield.applicationCategories = kinds.isEmpty ? nil : .specific(kinds)
    store.shield.webDomains = sites.isEmpty ? nil : sites
    store.shield.webDomainCategories = kinds.isEmpty ? nil : .specific(kinds)
  }

  static func addSample(_ id: String, minutes: Int) {
    guard let url = samplesFile else { return }
    let now = nowMs(), fresh = now - (state.registeredAt[id] ?? 0) < 120_000
    let line = "{\"groupId\":\"\(id)\",\"minutes\":\(minutes),\"at\":\(Int(now)),\"fresh\":\(fresh)}\n"
    if let h = try? FileHandle(forWritingTo: url) {
      defer { try? h.close() }
      _ = try? h.seekToEnd()
      try? h.write(contentsOf: Data(line.utf8))
    } else {
      try? Data(line.utf8).write(to: url)
    }
  }

  /// In the shape of the Flutter notification plugin, so a tap opens the right screen.
  static func notify(_ id: String, title: String, body: String, path: String) {
    guard plan.notify || path.hasPrefix("/pass") else { return }
    let c = UNMutableNotificationContent()
    c.title = title
    c.body = body
    c.sound = .default
    c.userInfo = [
      "NotificationId": abs(id.hashValue % 1_000_000) + 1_000_000, "payload": "{\"path\":\"\(path)\"}",
      "presentAlert": true, "presentSound": true, "presentBadge": false, "presentBanner": true, "presentList": true,
    ]
    UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "screen.\(id)", content: c, trigger: nil))
  }

  static func text(_ key: String, _ args: [String: String] = [:]) -> String {
    args.reduce(plan.texts[key] ?? "") { $0.replacingOccurrences(of: "{\($1.key)}", with: $1.value) }
  }

  /// End of the logical day that contains now.
  static func dayEnd() -> Double {
    let cal = Calendar.current, m = plan.dayStartMin
    let next = cal.nextDate(after: Date(), matching: DateComponents(hour: m / 60, minute: m % 60), matchingPolicy: .nextTime)
    return ((next ?? Date().addingTimeInterval(86400)).timeIntervalSince1970 * 1000).rounded()
  }
}

/// Names of monitored activities: `day|group`, `period|id`, `focus`, `pass|group`.
extension DeviceActivityName {
  static func day(_ id: String) -> Self { .init("day|\(id)") }
  static func period(_ id: String) -> Self { .init("period|\(id)") }
  static func pass(_ id: String) -> Self { .init("pass|\(id)") }
  static let focus = Self("focus")
  var parts: (kind: String, id: String) {
    let p = rawValue.split(separator: "|", maxSplits: 1).map(String.init)
    return (p.first ?? "", p.count > 1 ? p[1] : "")
  }
}
