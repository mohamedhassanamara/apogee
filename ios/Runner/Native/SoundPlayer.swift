import AVFoundation
import Flutter

/// Seamless loops for focus, and short effects that follow the Silent switch.
final class SoundPlayer {
  private let engine = AVAudioEngine()
  private var node: AVAudioPlayerNode?
  private var current: String?
  private var fade: Timer?
  private var effects: [String: AVAudioPlayer] = [:]

  init() {
    try? AVAudioSession.sharedInstance().setCategory(.ambient, options: .mixWithOthers)
    NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] n in
      let raw = n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
      if raw == AVAudioSession.InterruptionType.ended.rawValue { self?.resume() }
    }
  }

  private func url(_ name: String) -> URL? {
    let key = FlutterDartProject.lookupKey(forAsset: "assets/audio/\(name).caf")
    return Bundle.main.url(forResource: key, withExtension: nil)
  }

  private func resume() {
    guard let node, current != nil else { return }
    try? AVAudioSession.sharedInstance().setActive(true)
    try? engine.start()
    node.play()
  }

  func loop(_ name: String?, volume: Float) {
    guard let name else { return stop() }
    if name == current, let node {
      ramp(node, to: volume)
      return
    }
    guard let url = url(name), let file = try? AVAudioFile(forReading: url),
      let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length)),
      (try? file.read(into: buffer)) != nil
    else { return }
    if let old = node {
      old.stop()
      engine.detach(old)
    }
    // The user asked for this sound, so it plays in Silent mode and next to their own music.
    try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
    try? AVAudioSession.sharedInstance().setActive(true)
    let next = AVAudioPlayerNode()
    engine.attach(next)
    engine.connect(next, to: engine.mainMixerNode, format: buffer.format)
    next.volume = 0
    do { try engine.start() } catch { return }
    next.scheduleBuffer(buffer, at: nil, options: .loops)
    next.play()
    node = next
    current = name
    ramp(next, to: volume)
  }

  private func stop() {
    guard let node else { return }
    current = nil
    ramp(node, to: 0) { [weak self] in
      guard let self, self.current == nil else { return }
      node.stop()
      self.engine.stop()
      self.engine.detach(node)
      self.node = nil
      try? AVAudioSession.sharedInstance().setCategory(.ambient, options: .mixWithOthers)
      try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
  }

  private func ramp(_ node: AVAudioPlayerNode, to target: Float, then: (() -> Void)? = nil) {
    fade?.invalidate()
    let from = node.volume
    var step: Float = 0
    fade = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { t in
      step += 1
      node.volume = from + (target - from) * min(1, step / 20)
      if step >= 20 {
        t.invalidate()
        then?()
      }
    }
  }

  func effect(_ name: String) {
    if effects[name] == nil, let url = url("sfx_\(name)") { effects[name] = try? AVAudioPlayer(contentsOf: url) }
    guard let p = effects[name] else { return }
    p.currentTime = 0
    p.volume = 0.5
    p.play()
  }
}
