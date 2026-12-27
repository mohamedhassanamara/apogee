import Flutter
import Foundation
import UIKit

#if FULL
  import DeviceActivity
  import FamilyControls
  import SwiftUI

  /// The app side of Screen Time. Only part of the Full version.
  @MainActor
  final class ScreenTimeBridge {
    static let shared = ScreenTimeBridge()
    private let center = DeviceActivityCenter()

    static var mode: String {
      #if targetEnvironment(simulator)
        "simulator"
      #else
        "ios"
      #endif
    }

    var allowed: Bool {
      let s = AuthorizationCenter.shared.authorizationStatus
      return s != .notDetermined && s != .denied
    }

    func request() async -> String? {
      do {
        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        return nil
      } catch let e as FamilyControlsError {
        switch e {
        case .authorizationCanceled: return "canceled"
        case .restricted, .invalidAccountType: return "restricted"
        case .authorizationConflict: return "conflict"
        case .networkError: return "network"
        case .authenticationMethodUnavailable: return "passcode"
        default: return "failed"
        }
      } catch { return "failed" }
    }

    /// Number of chosen apps, categories and sites, nil when cancelled.
    func pick(_ id: String, title: String, done: String, cancel: String) async -> Int? {
      guard let root = UIApplication.shared.connectedScenes.compactMap({ ($0 as? UIWindowScene)?.keyWindow?.rootViewController }).first
      else { return nil }
      return await withCheckedContinuation { next in
        var host: UIViewController?
        let view = PickerView(selection: ScreenShared.selection(id) ?? FamilyActivitySelection(), title: title, doneLabel: done, cancelLabel: cancel) { s in
          host?.dismiss(animated: true)
          guard let s else { return next.resume(returning: nil) }
          ScreenShared.setSelection(id, s)
          next.resume(returning: s.applicationTokens.count + s.categoryTokens.count + s.webDomainTokens.count)
        }
        let h = UIHostingController(rootView: view)
        h.isModalInPresentation = true
        host = h
        var top = root
        while let up = top.presentedViewController { top = up }
        top.present(h, animated: true)
      }
    }

    /// Makes monitoring match the plan. Unchanged activities are left alone, because starting again restarts their counting.
    func apply(_ json: String) -> [String] {
      guard let plan = try? JSONDecoder().decode(ScreenPlan.self, from: Data(json.utf8)) else { return ["plan"] }
      ScreenShared.plan = plan
      var failed: [String] = [], keep = Set<DeviceActivityName>()
      let old = ScreenShared.state.registered

      func register(
        _ name: DeviceActivityName, _ print: String, _ schedule: DeviceActivitySchedule,
        _ events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:], day: String? = nil
      ) {
        keep.insert(name)
        if old[name.rawValue] == print, center.activities.contains(name) { return }
        ScreenShared.change {
          $0.registered[name.rawValue] = print
          if let day { $0.registeredAt[day] = nowMs() }
        }
        do { try center.startMonitoring(name, during: schedule, events: events) } catch {
          failed.append(name.rawValue)
          ScreenShared.change { $0.registered[name.rawValue] = nil }
        }
      }
      func clock(_ m: Int) -> DateComponents { DateComponents(hour: m / 60 % 24, minute: m % 60) }

      for g in plan.groups {
        guard let s = ScreenShared.selection(g.id) else { continue }
        let print = "\(plan.dayStartMin)/\(g.limitMin ?? 0)/\(ScreenShared.mark(g.id))"
        if old["day|\(g.id)"] != print {
          // Before iOS 17.4 a new registration starts at zero, so the known minutes are added by hand.
          let base: Int
          if #available(iOS 17.4, *) { base = 0 } else { base = lastMinutes[g.id] ?? 0 }
          ScreenShared.change { $0.base[g.id] = base }
        }
        let base = ScreenShared.state.base[g.id] ?? 0
        func event(_ minutes: Int) -> DeviceActivityEvent {
          let t = DateComponents(minute: max(1, minutes - base))
          if #available(iOS 17.4, *) {
            return .init(applications: s.applicationTokens, categories: s.categoryTokens, webDomains: s.webDomainTokens, threshold: t, includesPastActivity: true)
          }
          return .init(applications: s.applicationTokens, categories: s.categoryTokens, webDomains: s.webDomainTokens, threshold: t)
        }
        var events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]
        for m in plan.ladder where m > base { events[.init("use|\(m - base)")] = event(m) }
        if let l = g.limitMin {
          for (k, share) in [("half", 0.5), ("most", 0.8), ("max", 1.0)] {
            let m = max(1, Int((Double(l) * share).rounded()))
            events[.init("\(k)|\(max(1, m - base))")] = event(m)
          }
        }
        let end = (plan.dayStartMin + 1439) % 1440
        register(.day(g.id), print, .init(intervalStart: clock(plan.dayStartMin), intervalEnd: clock(end), repeats: true), events, day: g.id)
      }
      for p in plan.periods {
        register(
          .period(p.id), "\(p.startMin)-\(p.endMin)-\(p.days)",
          .init(intervalStart: clock(p.startMin), intervalEnd: clock(p.endMin), repeats: true))
      }
      if let until = plan.focusUntil, until > nowMs() {
        keep.insert(.focus)
        if ScreenShared.state.focus != until {
          // The end is registered first. Without a sure end there is no block.
          if monitor(.focus, until: Date(timeIntervalSince1970: until / 1000)) {
            ScreenShared.change { $0.focus = until }
          } else {
            failed.append("focus")
          }
        }
      } else {
        ScreenShared.change { $0.focus = nil }
      }
      let gone = center.activities.filter { !keep.contains($0) && $0.parts.kind != "pass" }
      if !gone.isEmpty { center.stopMonitoring(gone) }
      ScreenShared.change { s in
        let periods = Set(plan.periods.map(\.id)), limited = Set(plan.groups.filter { $0.shield && $0.limitMin != nil }.map(\.id))
        s.periods = s.periods.filter { periods.contains($0.key) }
        s.limits = s.limits.filter { limited.contains($0.key) }
        for n in gone { s.registered[n.rawValue] = nil }
      }
      ScreenShared.applyShields()
      return failed
    }

    /// Intervals must last 15 minutes or more, so a shorter one simply began a little earlier.
    private func monitor(_ name: DeviceActivityName, until end: Date, events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]) -> Bool {
      let start = min(Date(), end.addingTimeInterval(-16 * 60)), cal = Calendar.current
      let parts: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute, .second]
      do {
        try center.startMonitoring(
          name, during: .init(intervalStart: cal.dateComponents(parts, from: start), intervalEnd: cal.dateComponents(parts, from: end), repeats: false),
          events: events)
        return true
      } catch { return false }
    }

    /// Opens a group for some minutes of real use, inside one hour at most.
    func pass(_ id: String, minutes: Int) -> Bool {
      guard let s = ScreenShared.selection(id) else { return false }
      let end = Date().addingTimeInterval(3600)
      let event = DeviceActivityEvent(
        applications: s.applicationTokens, categories: s.categoryTokens, webDomains: s.webDomainTokens, threshold: DateComponents(minute: minutes))
      guard monitor(.pass(id), until: end, events: [.init("pass|\(minutes)"): event]) else { return false }
      ScreenShared.change {
        $0.passes[id] = end.timeIntervalSince1970 * 1000
        $0.pendingPass = nil
      }
      ScreenShared.applyShields()
      return true
    }

    private var lastMinutes: [String: Int] {
      var out: [String: Int] = [:]
      for s in samples() { if let id = s["groupId"] as? String, let m = s["minutes"] as? Int { out[id] = max(out[id] ?? 0, m) } }
      return out
    }

    private var taken: URL? { ScreenShared.folder?.appendingPathComponent("samples.taken") }

    /// Two steps, so nothing is lost when the app ends between reading and storing.
    func samples() -> [[String: Any]] {
      guard let from = ScreenShared.samplesFile, let to = taken else { return [] }
      let fm = FileManager.default
      if let fresh = try? Data(contentsOf: from) {
        let before = (try? Data(contentsOf: to)) ?? Data()
        try? fm.removeItem(at: from)
        try? (before + fresh).write(to: to, options: .atomic)
      }
      guard let all = try? String(contentsOf: to, encoding: .utf8) else { return [] }
      return all.split(separator: "\n").compactMap { try? JSONSerialization.jsonObject(with: Data($0.utf8)) as? [String: Any] }
    }

    func ack() { if let t = taken { try? FileManager.default.removeItem(at: t) } }

    /// The group whose shield was asked to open in the last ten minutes.
    func pending() -> String? {
      let s = ScreenShared.state
      guard let id = s.pendingPass, nowMs() - s.pendingAt < 600_000 else { return nil }
      ScreenShared.change { $0.pendingPass = nil }
      return id
    }

    /// Opens everything at once, whatever the reason was.
    func lift() {
      ScreenShared.change {
        $0.limits = [:]
        $0.periods = [:]
        $0.focus = nil
      }
      ScreenShared.store.clearAllSettings()
    }

    /// "Delete everything": no monitoring, no shields, no files.
    func forget() {
      center.stopMonitoring()
      ScreenShared.store.clearAllSettings()
      ScreenShared.defaults?.removePersistentDomain(forName: ScreenShared.group)
      if let f = ScreenShared.folder {
        for n in ["samples.jsonl", "samples.taken", "state.lock"] { try? FileManager.default.removeItem(at: f.appendingPathComponent(n)) }
      }
    }
  }

  private struct PickerView: View {
    @State var selection: FamilyActivitySelection
    let title: String, doneLabel: String, cancelLabel: String
    let finish: (FamilyActivitySelection?) -> Void
    var body: some View {
      NavigationStack {
        FamilyActivityPicker(selection: $selection)
          .navigationTitle(title)
          .navigationBarTitleDisplayMode(.inline)
          .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button(cancelLabel) { finish(nil) } }
            ToolbarItem(placement: .confirmationAction) { Button(doneLabel) { finish(selection) } }
          }
      }
    }
  }

  /// The report extension inside a Flutter screen.
  final class ExactPanelFactory: NSObject, FlutterPlatformViewFactory {
    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
    func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView { ExactPanel(args) }
  }

  final class ExactPanel: NSObject, FlutterPlatformView {
    private let host: UIHostingController<DeviceActivityReport>
    init(_ args: Any?) {
      let map = args as? [String: Any] ?? [:]
      let range = DateInterval(start: DeviceChannel.date(map["from"]), end: DeviceChannel.date(map["to"]))
      let all = ScreenShared.plan.groups.compactMap { ScreenShared.selection($0.id) }
      let filter = DeviceActivityFilter(
        segment: .daily(during: range), devices: .init([.iPhone]),
        applications: all.reduce(into: []) { $0.formUnion($1.applicationTokens) },
        categories: all.reduce(into: []) { $0.formUnion($1.categoryTokens) },
        webDomains: all.reduce(into: []) { $0.formUnion($1.webDomainTokens) })
      host = UIHostingController(rootView: DeviceActivityReport(.init("exact"), filter: filter))
      host.view.backgroundColor = .clear
      host.overrideUserInterfaceStyle = map["dark"] as? Bool == true ? .dark : .light
    }
    func view() -> UIView { host.view }
  }
#endif

/// Answers in both versions, so the Dart side asks the same questions everywhere.
@MainActor
enum ScreenCalls {
  static func handle(_ call: FlutterMethodCall, _ map: [String: Any], _ result: @escaping FlutterResult) {
    #if FULL
      let b = ScreenTimeBridge.shared
      switch call.method {
      case "screenMode": result(ScreenTimeBridge.mode)
      case "screenAllowed": result(b.allowed)
      case "screenRequest": Task { result(await b.request()) }
      case "screenPick":
        Task {
          result(
            await b.pick(
              map["id"] as? String ?? "", title: map["title"] as? String ?? "", done: map["done"] as? String ?? "",
              cancel: map["cancel"] as? String ?? ""))
        }
      case "screenApply": result(b.apply(call.arguments as? String ?? ""))
      case "screenSamples": result(b.samples())
      case "screenAck":
        b.ack()
        result(nil)
      case "screenPass": result(b.pass(map["id"] as? String ?? "", minutes: map["minutes"] as? Int ?? 5))
      case "screenPending": result(b.pending())
      case "screenDrop":
        ScreenShared.setSelection(call.arguments as? String ?? "", nil)
        result(nil)
      case "screenLift":
        b.lift()
        result(nil)
      case "screenForget":
        b.forget()
        result(nil)
      default: result(FlutterMethodNotImplemented)
      }
    #else
      result(call.method == "screenMode" ? "manual" : nil)
    #endif
  }
}
