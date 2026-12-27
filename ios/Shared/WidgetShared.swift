import ActivityKit
import Foundation
import WidgetKit

/// What the app prepares for the widgets. Written by `lib/app/widget_service.dart`.
struct Snapshot: Codable {
  struct Moment: Codable { var at: Double; var kind, label, title, detail, path: String }
  struct Item: Codable { var title, time: String; var end: Double? }
  struct Habit: Codable, Identifiable { var id, title, icon: String; var color: Int; var done, tap: Bool }
  struct Day: Codable {
    var day: String
    var from, to: Double
    var done, total: Int
    var moments: [Moment]
    var list: [Item]
    var habits: [Habit]
  }
  var hidden: Bool
  var streak: Int
  var secured: Bool
  var days: [Day]
  var texts: [String: String]
}

/// A tap on a habit, waiting for the app. The app turns it into the same command as a tap inside Apogee.
struct HabitTap: Codable { var op, habit, day: String; var on: Bool; var at: Double }

enum WidgetStore {
  static let folder: URL? = (Bundle.main.object(forInfoDictionaryKey: "ApogeeGroup") as? String)
    .flatMap { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) }
  private static var file: URL? { folder?.appendingPathComponent("widgets.json") }
  private static var inbox: URL? { folder?.appendingPathComponent("taps.json") }

  static func write(_ json: String) {
    guard let file else { return }
    try? Data(json.utf8).write(to: file, options: .atomic)
    WidgetCenter.shared.reloadAllTimelines()
  }

  /// The snapshot with the taps the app has not seen yet already in it.
  static func read() -> Snapshot? {
    guard let file, let data = try? Data(contentsOf: file), var s = try? JSONDecoder().decode(Snapshot.self, from: data) else { return nil }
    for t in taps() {
      for d in s.days.indices where s.days[d].day == t.day {
        for h in s.days[d].habits.indices where s.days[d].habits[h].id == t.habit { s.days[d].habits[h].done = t.on }
      }
    }
    return s
  }

  static func taps() -> [HabitTap] {
    guard let inbox, let data = try? Data(contentsOf: inbox) else { return [] }
    return (try? JSONDecoder().decode([HabitTap].self, from: data)) ?? []
  }

  /// App and widget are two processes, so every change of the inbox holds a file lock.
  private static func change(_ body: (inout [HabitTap]) -> Void) {
    guard let folder, let inbox else { return }
    let fd = open(folder.appendingPathComponent("taps.lock").path, O_CREAT | O_RDWR, 0o600)
    if fd >= 0 { flock(fd, LOCK_EX) }
    defer { if fd >= 0 { flock(fd, LOCK_UN); close(fd) } }
    var all = taps()
    body(&all)
    if let data = try? JSONEncoder().encode(all) { try? data.write(to: inbox, options: .atomic) }
  }

  static func tap(habit: String, day: String, on: Bool) {
    change { all in
      // Only the last tap on a habit matters.
      all.removeAll { $0.habit == habit && $0.day == day }
      all.append(HabitTap(op: UUID().uuidString, habit: habit, day: day, on: on, at: Date().timeIntervalSince1970 * 1000))
    }
  }

  static func forget(_ ops: [String]) { change { $0.removeAll { ops.contains($0.op) } } }

  static func link(_ path: String) -> URL { URL(string: "apogee://open\(path)") ?? URL(string: "apogee://open/today")! }
}

/// The focus timer on the Lock Screen and in the Dynamic Island. iOS counts by itself, Apogee only says from when to when.
struct FocusAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    var title, label, paused, over: String
    var start, end: Date
    var countUp: Bool
    /// Seconds shown while the timer stands still.
    var pausedSec: Int?
  }
  var id: String
}
