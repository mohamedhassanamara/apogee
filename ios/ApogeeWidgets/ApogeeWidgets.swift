import AppIntents
import SwiftUI
import WidgetKit

@main
struct ApogeeWidgets: WidgetBundle {
  var body: some Widget {
    NextWidget()
    TodayWidget()
    HabitsWidget()
    StreakWidget()
    FocusLive()
  }
}

// MARK: - Time

struct Entry: TimelineEntry {
  let date: Date
  var snapshot: Snapshot?

  var ms: Double { date.timeIntervalSince1970 * 1000 }
  /// Nil when the app was not opened for two days. Then nothing is claimed about today.
  var day: Snapshot.Day? { snapshot?.days.first { $0.from <= ms && ms < $0.to } }
  var moment: Snapshot.Moment? { day?.moments.last { $0.at <= ms } ?? day?.moments.first }
  var hidden: Bool { snapshot?.hidden ?? false }
  var list: [Snapshot.Item] { (day?.list ?? []).filter { ($0.end ?? .infinity) > ms } }
  func text(_ key: String) -> String { snapshot?.texts[key] ?? "" }
  var empty: String { hidden ? text("locked") : (snapshot?.texts["open"] ?? "Open Apogee to see your day") }
}

struct Provider: TimelineProvider {
  func placeholder(in context: Context) -> Entry { Entry(date: .now, snapshot: .sample) }
  func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
    let real = Entry(date: .now, snapshot: WidgetStore.read())
    completion(context.isPreview && real.day == nil ? Entry(date: .now, snapshot: .sample) : real)
  }
  func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
    let s = WidgetStore.read(), now = Date()
    var at: Set<Double> = []
    for d in s?.days ?? [] {
      at.formUnion([d.from, d.to])
      at.formUnion(d.moments.map(\.at))
      at.formUnion(d.list.compactMap(\.end))
    }
    let later = at.map { Date(timeIntervalSince1970: $0 / 1000) }.filter { $0 > now }.sorted().prefix(60)
    completion(Timeline(entries: ([now] + later).map { Entry(date: $0, snapshot: s) }, policy: .never))
  }
}

// MARK: - Look

extension Font {
  static func display(_ size: CGFloat) -> Font { .custom("Bricolage-700", size: size, relativeTo: .title2) }
  static func strong(_ size: CGFloat) -> Font { .custom("Figtree-600", size: size, relativeTo: .body) }
  static func plain(_ size: CGFloat) -> Font { .custom("Figtree-500", size: size, relativeTo: .caption) }
}

func symbol(_ icon: String) -> String {
  [
    "briefcase": "briefcase.fill", "heart": "heart.fill", "book": "book.fill", "house": "house.fill", "dumbbell": "dumbbell.fill",
    "droplet": "drop.fill", "sparkles": "sparkles", "users": "person.2.fill", "brain": "brain", "leaf": "leaf.fill",
    "music": "music.note", "palette": "paintpalette.fill", "moon": "moon.fill", "sun": "sun.max.fill", "footprints": "figure.walk",
    "pencil": "pencil", "graduation": "graduationcap.fill", "wallet": "wallet.pass.fill", "utensils": "fork.knife",
    "smile": "face.smiling", "phoneOff": "iphone.slash", "target": "target", "star": "star.fill", "sprout": "leaf.fill",
  ][icon] ?? "circle.fill"
}

func symbol(kind: String) -> String {
  [
    "focus": "timer", "run": "play.fill", "launch": "sunrise.fill", "landing": "moon.stars.fill", "routine": "list.bullet",
    "task": "circle", "block": "calendar", "suggestion": "sparkles", "later": "clock", "clear": "checkmark.circle",
  ][kind] ?? "circle"
}

extension View {
  func sky() -> some View { containerBackground(for: .widget) { Tokens.surface } }
}

struct Note: View {
  let text: String
  var body: some View {
    Text(text).font(.plain(14)).foregroundStyle(Tokens.textMuted).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
  }
}

struct Ring: View {
  let value: Double
  var width: CGFloat = 6
  var body: some View {
    ZStack {
      Circle().stroke(Tokens.surfaceSunken, lineWidth: width)
      Circle().trim(from: 0, to: value).stroke(Tokens.success, style: StrokeStyle(lineWidth: width, lineCap: .round)).rotationEffect(.degrees(-90))
        .widgetAccentable()
    }
  }
}

// MARK: - Next Action

struct NextWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "next", provider: Provider()) { NextView(entry: $0).sky() }
      .configurationDisplayName("Next Action")
      .description("The one thing that comes next.")
      .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline])
  }
}

struct NextView: View {
  @Environment(\.widgetFamily) private var family
  let entry: Entry
  var body: some View {
    let m = entry.hidden ? nil : entry.moment
    Group {
      switch family {
      case .accessoryInline:
        Label(m?.title ?? entry.empty, systemImage: symbol(kind: m?.kind ?? "")).privacySensitive()
      case .accessoryRectangular:
        VStack(alignment: .leading, spacing: 1) {
          if let m {
            Text(m.label).font(.plain(13)).foregroundStyle(.secondary)
            Text(m.title).font(.strong(16)).widgetAccentable().privacySensitive().lineLimit(m.detail.isEmpty ? 2 : 1)
            if !m.detail.isEmpty { Text(m.detail).font(.plain(13)).foregroundStyle(.secondary) }
          } else {
            Text(entry.empty).font(.plain(14))
          }
        }.frame(maxWidth: .infinity, alignment: .leading)
      default:
        if let m {
          VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
              Image(systemName: symbol(kind: m.kind)).font(.system(size: 13, weight: .semibold))
              Text(m.label).font(.strong(13)).lineLimit(1).minimumScaleFactor(0.8)
            }.foregroundStyle(Tokens.primaryText).widgetAccentable()
            Spacer(minLength: 2)
            Text(m.title).font(.display(family == .systemSmall ? 19 : 24)).foregroundStyle(Tokens.text)
              .lineLimit(family == .systemSmall ? 4 : 2).minimumScaleFactor(0.8).privacySensitive()
            if !m.detail.isEmpty { Text(m.detail).font(.plain(13)).foregroundStyle(Tokens.textMuted).lineLimit(1) }
          }.frame(maxWidth: .infinity, alignment: .leading)
        } else {
          Note(text: entry.empty)
        }
      }
    }
    .widgetURL(WidgetStore.link(m?.path ?? "/today"))
  }
}

// MARK: - Today

struct TodayWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "today", provider: Provider()) { TodayView(entry: $0).sky() }
      .configurationDisplayName("Today")
      .description("Your plan, priorities and habits at a glance.")
      .supportedFamilies([.systemMedium, .systemLarge, .accessoryRectangular])
  }
}

struct TodayView: View {
  @Environment(\.widgetFamily) private var family
  let entry: Entry
  var body: some View {
    let kept = entry.day?.habits.filter(\.done).count ?? 0, all = entry.day?.habits.count ?? 0
    let done = entry.day?.done ?? 0, total = entry.day?.total ?? 0
    Group {
      if entry.day == nil {
        family == .accessoryRectangular ? AnyView(Text(entry.empty).font(.plain(14))) : AnyView(Note(text: entry.empty))
      } else if family == .accessoryRectangular {
        VStack(alignment: .leading, spacing: 1) {
          Text(entry.text("today")).font(.strong(15)).widgetAccentable()
          Text("\(done)/\(total) \(entry.text("priorities"))").font(.plain(14))
          Text("\(kept)/\(all) \(entry.text("kept"))").font(.plain(14))
        }.frame(maxWidth: .infinity, alignment: .leading)
      } else {
        VStack(alignment: .leading, spacing: 8) {
          HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(entry.text("today")).font(.display(19)).foregroundStyle(Tokens.text)
            Spacer(minLength: 0)
            count(done, total, "flag.fill", entry.text("priorities"), Tokens.primaryText)
            count(kept, all, "leaf.fill", entry.text("habits"), Tokens.successText)
          }
          if entry.list.isEmpty {
            Note(text: entry.hidden ? entry.text("locked") : entry.text("free"))
          } else {
            ForEach(Array(entry.list.prefix(family == .systemLarge ? 5 : 3).enumerated()), id: \.offset) { _, x in
              HStack(spacing: 10) {
                Text(x.time).font(.plain(13)).monospacedDigit().foregroundStyle(Tokens.textMuted).frame(width: 42, alignment: .leading)
                Text(x.title).font(.strong(15)).foregroundStyle(Tokens.text).lineLimit(1).privacySensitive()
              }
            }
            Spacer(minLength: 0)
          }
          if family == .systemLarge, !entry.hidden, let habits = entry.day?.habits, !habits.isEmpty {
            Divider().overlay(Tokens.line)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10, alignment: .leading), count: 2), spacing: 2) {
              ForEach(habits.offered.prefix(6)) { HabitRow(entry: entry, habit: $0) }
            }
          }
        }
      }
    }
    .widgetURL(WidgetStore.link("/today"))
  }

  private func count(_ n: Int, _ of: Int, _ icon: String, _ name: String, _ color: Color) -> some View {
    HStack(spacing: 4) {
      Image(systemName: icon).font(.system(size: 11, weight: .semibold))
      Text("\(n)/\(of)").font(.strong(14)).monospacedDigit()
    }
    .foregroundStyle(color).accessibilityElement(children: .ignore).accessibilityLabel("\(n)/\(of) \(name)")
  }
}

// MARK: - Habits

struct ToggleHabit: AppIntent {
  static let title: LocalizedStringResource = "Keep a habit"
  static let isDiscoverable = false
  @Parameter(title: "Habit") var habit: String
  @Parameter(title: "Day") var day: String
  @Parameter(title: "Kept") var on: Bool
  init() {}
  init(habit: String, day: String, on: Bool) {
    self.habit = habit
    self.day = day
    self.on = on
  }
  func perform() async throws -> some IntentResult {
    WidgetStore.tap(habit: habit, day: day, on: on)
    WidgetCenter.shared.reloadAllTimelines()
    return .result()
  }
}

struct HabitsWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "habits", provider: Provider()) { HabitsView(entry: $0).sky() }
      .configurationDisplayName("Habits")
      .description("Keep a habit without opening Apogee.")
      .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
  }
}

struct HabitsView: View {
  @Environment(\.widgetFamily) private var family
  let entry: Entry
  var body: some View {
    let all = entry.day?.habits ?? [], kept = all.filter(\.done).count
    Group {
      if family == .accessoryCircular {
        Gauge(value: Double(kept), in: 0...Double(max(all.count, 1))) {
          Image(systemName: "leaf.fill")
        } currentValueLabel: {
          Text("\(kept)/\(all.count)").font(.strong(15))
        }
        .gaugeStyle(.accessoryCircular).accessibilityLabel("\(kept)/\(all.count) \(entry.text("kept"))")
      } else if entry.day == nil {
        Note(text: entry.empty)
      } else if all.isEmpty {
        Note(text: entry.text("noHabits"))
      } else if entry.hidden {
        ZStack {
          Ring(value: Double(kept) / Double(all.count), width: 9)
          Text("\(kept)/\(all.count)").font(.display(24)).foregroundStyle(Tokens.text)
        }.padding(6).accessibilityElement(children: .ignore).accessibilityLabel("\(kept)/\(all.count) \(entry.text("kept"))")
      } else {
        // Open ones first, so the widget always offers something to do.
        let shown = Array(all.offered.prefix(family == .systemSmall ? 3 : 6))
        VStack(alignment: .leading, spacing: 4) {
          HStack {
            Text(entry.text("habits")).font(.strong(14)).foregroundStyle(Tokens.textMuted)
            Spacer()
            Text("\(kept)/\(all.count)").font(.strong(14)).monospacedDigit().foregroundStyle(Tokens.successText)
          }
          LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 10, alignment: .leading), count: family == .systemSmall ? 1 : 2), spacing: 2
          ) { ForEach(shown) { HabitRow(entry: entry, habit: $0) } }
          Spacer(minLength: 0)
        }
      }
    }
    .widgetURL(WidgetStore.link("/today"))
  }
}

extension [Snapshot.Habit] {
  /// First what can be kept right here, then what fills itself, then what is done.
  var offered: [Snapshot.Habit] { filter { !$0.done && $0.tap } + filter { !$0.done && !$0.tap } + filter(\.done) }
}

struct HabitRow: View {
  let entry: Entry
  let habit: Snapshot.Habit
  var body: some View {
    let h = habit
    let look = HStack(spacing: 8) {
      Image(systemName: h.done ? "checkmark.circle.fill" : symbol(h.icon))
        .font(.system(size: h.done ? 22 : 13, weight: .semibold))
        .foregroundStyle(h.done ? Tokens.success : Tokens.areas[max(0, h.color - 1) % Tokens.areas.count])
        .frame(width: 26, height: 26)
        .background(Circle().fill(h.done ? .clear : Tokens.surfaceSunken))
      Text(h.title).font(.strong(13)).foregroundStyle(h.done ? Tokens.textMuted : Tokens.text).lineLimit(2).minimumScaleFactor(0.85)
        .privacySensitive()
      Spacer(minLength: 0)
    }
    .frame(height: 35).contentShape(Rectangle())
    if h.tap, let day = entry.day?.day {
      Button(intent: ToggleHabit(habit: h.id, day: day, on: !h.done)) { look }.buttonStyle(.plain)
        .accessibilityLabel(entry.text(h.done ? "undo" : "keep").replacingOccurrences(of: "{title}", with: h.title))
    } else {
      look
    }
  }
}

// MARK: - Streak

struct StreakWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "streak", provider: Provider()) { StreakView(entry: $0).sky() }
      .configurationDisplayName("Streak")
      .description("Days in a row that counted.")
      .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryInline])
  }
}

struct StreakView: View {
  @Environment(\.widgetFamily) private var family
  let entry: Entry
  var body: some View {
    let n = entry.snapshot?.streak ?? 0, fresh = entry.day != nil && entry.day?.day == entry.snapshot?.days.first?.day
    Group {
      switch family {
      case .accessoryInline: Label("\(n) \(entry.text("days"))", systemImage: "flame.fill")
      case .accessoryCircular:
        ZStack {
          AccessoryWidgetBackground()
          VStack(spacing: 0) {
            Image(systemName: "flame.fill").font(.system(size: 14))
            Text("\(n)").font(.display(20))
          }.widgetAccentable()
        }.accessibilityElement(children: .ignore).accessibilityLabel("\(n) \(entry.text("days"))")
      default:
        if entry.snapshot == nil {
          Note(text: entry.empty)
        } else {
          VStack(alignment: .leading, spacing: 0) {
            Image(systemName: "flame.fill").font(.system(size: 22)).foregroundStyle(Tokens.primary).widgetAccentable()
            Spacer(minLength: 0)
            if n > 0 { Text("\(n)").font(.display(42)).foregroundStyle(Tokens.text) }
            Text(entry.text("days")).font(.strong(15)).foregroundStyle(Tokens.text)
            if fresh {
              Text(entry.text(entry.snapshot!.secured ? "secured" : "notYet")).font(.plain(13)).foregroundStyle(Tokens.textMuted)
            }
          }.frame(maxWidth: .infinity, alignment: .leading)
        }
      }
    }
    .widgetURL(WidgetStore.link("/station"))
  }
}

// MARK: - Focus timer

struct FocusLive: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: FocusAttributes.self) { c in
      HStack(spacing: 14) {
        Image(systemName: "timer").font(.system(size: 22, weight: .semibold)).foregroundStyle(Tokens.primary)
        VStack(alignment: .leading, spacing: 6) {
          Text(c.state.title).font(.strong(17)).foregroundStyle(Tokens.nightText).lineLimit(1).privacySensitive()
          Bar(state: c.state, over: c.isStale)
        }
        Clock(state: c.state, over: c.isStale, size: 28).frame(maxWidth: 104, alignment: .trailing)
      }
      .padding(16)
      .activityBackgroundTint(Tokens.night).activitySystemActionForegroundColor(Tokens.nightText)
      .widgetURL(WidgetStore.link("/focus"))
    } dynamicIsland: { c in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          Label(c.state.label, systemImage: "timer").font(.strong(14)).foregroundStyle(Tokens.primary)
        }
        DynamicIslandExpandedRegion(.trailing) { Clock(state: c.state, over: c.isStale, size: 22).frame(maxWidth: 90, alignment: .trailing) }
        DynamicIslandExpandedRegion(.bottom) {
          VStack(alignment: .leading, spacing: 8) {
            Text(c.state.title).font(.strong(16)).lineLimit(1).privacySensitive()
            Bar(state: c.state, over: c.isStale)
          }.frame(maxWidth: .infinity, alignment: .leading)
        }
      } compactLeading: {
        Image(systemName: "timer").foregroundStyle(Tokens.primary)
      } compactTrailing: {
        Clock(state: c.state, over: c.isStale, size: 14).frame(maxWidth: 54, alignment: .trailing)
      } minimal: {
        Image(systemName: c.state.pausedSec != nil ? "pause.fill" : "timer").foregroundStyle(Tokens.primary)
      }
      .widgetURL(WidgetStore.link("/focus"))
    }
  }
}

struct Clock: View {
  let state: FocusAttributes.ContentState
  let over: Bool
  let size: CGFloat
  var body: some View {
    Group {
      if let s = state.pausedSec {
        Label(String(format: "%d:%02d", max(s, 0) / 60, max(s, 0) % 60), systemImage: "pause.fill").labelStyle(.titleAndIcon)
          .accessibilityLabel(state.paused)
      } else if over {
        Text(size < 20 ? "0:00" : state.over)
      } else if state.countUp {
        Text(state.start, style: .timer)
      } else {
        Text(timerInterval: state.start...max(state.end, state.start), countsDown: true)
      }
    }
    .font(.display(over && size >= 20 ? 16 : (state.pausedSec != nil ? size * 0.75 : size))).monospacedDigit().multilineTextAlignment(.trailing)
    .lineLimit(1).minimumScaleFactor(0.7)
  }
}

struct Bar: View {
  let state: FocusAttributes.ContentState
  let over: Bool
  var body: some View {
    let all = max(state.end.timeIntervalSince(state.start), 1)
    if state.countUp {
      Text(state.pausedSec == nil ? state.label : state.paused).font(.plain(13)).foregroundStyle(Tokens.nightMuted)
    } else if let s = state.pausedSec {
      ProgressView(value: min(max(1 - Double(s) / all, 0), 1)).tint(Tokens.primary)
    } else if over {
      ProgressView(value: 1).tint(Tokens.success)
    } else {
      ProgressView(timerInterval: state.start...max(state.end, state.start), countsDown: false) { EmptyView() } currentValueLabel: { EmptyView() }
        .tint(Tokens.primary)
    }
  }
}

// MARK: - Gallery

extension Snapshot {
  /// Shown in the widget gallery before the app has ever run.
  static var sample: Snapshot {
    let now = Date().timeIntervalSince1970 * 1000, day = 86_400_000.0
    func habit(_ t: String, _ i: String, _ c: Int, _ d: Bool) -> Habit { Habit(id: t, title: t, icon: i, color: c, done: d, tap: false) }
    return Snapshot(
      hidden: false, streak: 12, secured: true,
      days: [
        Day(
          day: "", from: now - day / 2, to: now + day / 2, done: 1, total: 3,
          moments: [Moment(at: now - 1, kind: "task", label: "Now", title: "Write the outline", detail: "until 11:00", path: "/today")],
          list: [
            Item(title: "Write the outline", time: "10:00", end: nil), Item(title: "Lunch", time: "12:30", end: nil),
            Item(title: "Call the bank", time: "15:00", end: nil),
          ],
          habits: [habit("Read", "book", 2, true), habit("Move", "footprints", 3, false), habit("Drink water", "droplet", 7, false)])
      ],
      texts: ["today": "Today", "habits": "Habits", "priorities": "priorities", "kept": "kept", "days": "days streak", "secured": "Today counts"])
  }
}
