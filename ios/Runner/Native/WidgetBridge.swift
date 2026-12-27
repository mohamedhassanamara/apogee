import ActivityKit
import Foundation

/// Hands the snapshot to the widgets, their taps to Dart, and keeps the Live Activity equal to the running session.
enum WidgetBridge {
  /// The page a tapped widget asked for. Kept until Dart is ready to take it.
  private static var wanted: String?
  static var opened: (() -> Void)?

  static func open(_ url: URL) {
    guard url.scheme == "apogee", url.host == "open" else { return }
    wanted = url.path
    opened?()
  }

  static func takeOpen() -> String? {
    defer { wanted = nil }
    return wanted
  }

  static var taps: String? {
    (try? JSONEncoder().encode(WidgetStore.taps())).flatMap { String(data: $0, encoding: .utf8) }
  }

  @MainActor static func focus(_ m: [String: Any]?) async {
    guard let m, let id = m["id"] as? String else {
      for a in Activity<FocusAttributes>.activities { await a.end(nil, dismissalPolicy: .immediate) }
      return
    }
    let end = DeviceChannel.date(m["end"]), countUp = m["countUp"] as? Bool ?? false, still = m["pausedSec"] as? Int
    let state = FocusAttributes.ContentState(
      title: m["title"] as? String ?? "", label: m["label"] as? String ?? "", paused: m["paused"] as? String ?? "",
      over: m["over"] as? String ?? "", start: DeviceChannel.date(m["start"]), end: end, countUp: countUp, pausedSec: still)
    // Once stale, the view says that the time is up. Nobody has to wake the app for that.
    let content = ActivityContent(state: state, staleDate: countUp || still != nil ? nil : end)
    var found = false
    for a in Activity<FocusAttributes>.activities {
      if a.attributes.id == id, !found, a.activityState == .active || a.activityState == .stale {
        found = true
        await a.update(content)
      } else {
        await a.end(nil, dismissalPolicy: .immediate)
      }
    }
    guard !found, ActivityAuthorizationInfo().areActivitiesEnabled, countUp || still != nil || end > Date() else { return }
    do {
      _ = try Activity.request(attributes: FocusAttributes(id: id), content: content)
    } catch {
      NSLog("Live Activity not started: \(error)")
    }
  }
}
