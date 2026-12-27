import AVFoundation
import Flutter
import UIKit

/// Everything the Dart side asks from iOS through `apogee/device`.
final class DeviceChannel {
  private let channel: FlutterMethodChannel
  private let sound = SoundPlayer()
  private let voice = AVSpeechSynthesizer()
  private var brightnessBefore: CGFloat?

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "apogee/device", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
    WidgetBridge.opened = { [weak self] in self?.channel.invokeMethod("opened", arguments: nil) }
    UIDevice.current.isBatteryMonitoringEnabled = true
  }

  private var screen: UIScreen? {
    UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.screen }.first
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let map = call.arguments as? [String: Any] ?? [:]
    func answer<T>(_ work: @escaping () async -> T) {
      Task { @MainActor in result(await work()) }
    }
    switch call.method {
    case "keepAwake":
      UIApplication.shared.isIdleTimerDisabled = call.arguments as? Bool ?? false
      result(nil)
    case "speak":
      voice.stopSpeaking(at: .immediate)
      voice.speak(AVSpeechUtterance(string: call.arguments as? String ?? ""))
      result(nil)
    case "stopSpeaking":
      voice.stopSpeaking(at: .immediate)
      result(nil)
    case "battery":
      let level = UIDevice.current.batteryLevel
      result(level < 0 ? nil : Double(level))
    case "charging":
      result([.charging, .full].contains(UIDevice.current.batteryState))
    case "brightness":
      if let value = call.arguments as? Double {
        if brightnessBefore == nil { brightnessBefore = screen?.brightness }
        screen?.brightness = CGFloat(value)
      } else if let before = brightnessBefore {
        screen?.brightness = before
        brightnessBefore = nil
      }
      result(nil)
    case "openSettings":
      if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
      result(nil)
    case "soundscape":
      sound.loop(map["name"] as? String, volume: Float(map["volume"] as? Double ?? 0.6))
      result(nil)
    case "sfx":
      sound.effect(call.arguments as? String ?? "")
      result(nil)

    case "widgetWrite":
      WidgetStore.write(call.arguments as? String ?? "")
      result(nil)
    case "widgetTaps": result(WidgetBridge.taps)
    case "widgetTapsDone":
      WidgetStore.forget(call.arguments as? [String] ?? [])
      result(nil)
    case "liveFocus":
      let state = call.arguments as? [String: Any]
      Task { @MainActor in
        await WidgetBridge.focus(state)
        result(nil)
      }
    case "takeOpen": result(WidgetBridge.takeOpen())

    case "alarmKit": result(WakeAlarms.supported)
    case "alarmAccess": result(WakeAlarms.access)
    case "alarmRequest": answer { await WakeAlarms.request() }
    case "alarmSet": answer { await WakeAlarms.replace(map) }
    case "alarmPendingCheck": result(WakeAlarms.pendingCheck)
    case "alarmCheckDone":
      WakeAlarms.checkDone()
      result(nil)

    case "healthAvailable": result(HealthReader.available)
    case "healthRequest": answer { await HealthReader.shared.request() }
    case "healthSleep": answer { await HealthReader.shared.sleep(since: Self.date(call.arguments)) }
    case "healthWorkouts": answer { await HealthReader.shared.workouts(since: Self.date(call.arguments)) }
    case "healthSteps": answer { await HealthReader.shared.steps(since: Self.date(call.arguments)) }

    default:
      if call.method.hasPrefix("screen") {
        MainActor.assumeIsolated { ScreenCalls.handle(call, map, result) }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  static func date(_ ms: Any?) -> Date { Date(timeIntervalSince1970: ((ms as? NSNumber)?.doubleValue ?? 0) / 1000) }
}

extension Date {
  var ms: Int { Int((timeIntervalSince1970 * 1000).rounded()) }
}
