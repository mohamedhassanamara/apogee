import DeviceActivity
import Foundation

/// Runs for a moment whenever a threshold is reached or a period begins or ends, even when the app is closed.
final class ScreenMonitor: DeviceActivityMonitor {
  override func intervalDidStart(for activity: DeviceActivityName) {
    super.intervalDidStart(for: activity)
    let (kind, id) = activity.parts
    switch kind {
    case "day":
      ScreenShared.change { s in
        s.limits[id] = nil
        s.told.removeAll { $0.hasPrefix("\(id):") }
        // A new day starts counting at zero. Registering again in the middle of a day keeps its base.
        if nowMs() - (s.registeredAt[id] ?? 0) > 120_000 { s.base[id] = 0 }
      }
    case "period":
      guard let p = ScreenShared.plan.periods.first(where: { $0.id == id }), let end = Self.end(of: p) else { return }
      ScreenShared.change { $0.periods[id] = end }
    default: break
    }
    ScreenShared.applyShields()
  }

  override func intervalDidEnd(for activity: DeviceActivityName) {
    super.intervalDidEnd(for: activity)
    let (kind, id) = activity.parts
    ScreenShared.change { s in
      switch kind {
      case "day": s.limits[id] = nil
      case "period": s.periods[id] = nil
      case "focus": s.focus = nil
      case "pass": s.passes[id] = nil
      default: break
      }
    }
    ScreenShared.applyShields()
  }

  override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
    super.eventDidReachThreshold(event, activity: activity)
    let (kind, id) = activity.parts, part = event.rawValue.split(separator: "|").map(String.init)
    if kind == "pass" {
      ScreenShared.change { $0.passes[id] = nil }
      ScreenShared.applyShields()
      DeviceActivityCenter().stopMonitoring([activity])
      return
    }
    guard kind == "day", part.count == 2, let minutes = Int(part[1]) else { return }
    let plan = ScreenShared.plan, base = ScreenShared.state.base[id] ?? 0
    guard let group = plan.groups.first(where: { $0.id == id }) else { return }
    if part[0] == "use" {
      ScreenShared.addSample(id, minutes: minutes + base)
      return
    }
    guard let limit = group.limitMin else { return }
    // Thresholds are known to fire far too early now and then. Nobody can use an app longer than the day has lasted.
    let sinceStart = 1440 - (ScreenShared.dayEnd() - nowMs()) / 60000
    guard Double(minutes + base) <= sinceStart + 2 else { return }
    let first = ScreenShared.change { s -> Bool in
      if part[0] == "max", group.shield { s.limits[id] = ScreenShared.dayEnd() }
      let key = "\(id):\(part[0])"
      if s.told.contains(key) { return false }
      s.told.append(key)
      return true
    }
    if part[0] == "max" { ScreenShared.applyShields() }
    guard first else { return }
    ScreenShared.notify(
      "\(id).\(part[0])", title: group.name,
      body: ScreenShared.text(part[0], ["left": "\(max(0, limit - minutes - base))"]), path: "/screentime")
  }

  /// Null when the period does not begin on this weekday.
  static func end(of p: ScreenPlan.Period, now: Date = Date()) -> Double? {
    let cal = Calendar.current, c = cal.dateComponents([.hour, .minute], from: now), minute = c.hour! * 60 + c.minute!
    // After midnight, a period that began in the evening belongs to the day before.
    let began = p.endMin <= p.startMin && minute < p.endMin ? cal.date(byAdding: .day, value: -1, to: now)! : now
    let iso = (cal.component(.weekday, from: began) + 5) % 7 + 1
    guard p.days.contains(iso) else { return nil }
    let day = cal.startOfDay(for: began), over = p.endMin <= p.startMin ? 1 : 0
    guard let d = cal.date(byAdding: .day, value: over, to: day),
      let end = cal.date(bySettingHour: p.endMin / 60 % 24, minute: p.endMin % 60, second: 0, of: d), end > now
    else { return nil }
    return (end.timeIntervalSince1970 * 1000).rounded()
  }
}
