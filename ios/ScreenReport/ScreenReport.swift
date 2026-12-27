import DeviceActivity
import ExtensionKit
import FamilyControls
import ManagedSettings
import SwiftUI

/// Exact minutes, drawn by iOS inside the app. These numbers cannot leave this extension.
@main
struct ScreenReport: DeviceActivityReportExtension {
  var body: some DeviceActivityReportScene {
    ExactScene { ExactView(rows: $0) }
  }
}

struct ExactRow: Identifiable {
  let id: String
  let name: String
  let seconds: Double
}

struct ExactScene: DeviceActivityReportScene {
  let context = DeviceActivityReport.Context("exact")
  let content: ([ExactRow]) -> ExactView

  func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> [ExactRow] {
    let groups = ScreenShared.plan.groups.map { ($0, ScreenShared.selection($0.id)) }
    var sum: [String: Double] = [:]
    for await device in data {
      for await segment in device.activitySegments {
        for await category in segment.categories {
          for await app in category.applications {
            for (g, s) in groups {
              guard let s else { continue }
              let byApp = app.application.token.map(s.applicationTokens.contains) ?? false
              let byKind = category.category.token.map(s.categoryTokens.contains) ?? false
              if byApp || byKind { sum[g.id, default: 0] += app.totalActivityDuration }
            }
          }
          for await site in category.webDomains {
            for (g, s) in groups {
              guard let s, site.webDomain.token.map(s.webDomainTokens.contains) ?? false else { continue }
              sum[g.id, default: 0] += site.totalActivityDuration
            }
          }
        }
      }
    }
    return groups.map { ExactRow(id: $0.0.id, name: $0.0.name, seconds: sum[$0.0.id] ?? 0) }
  }
}

struct ExactView: View {
  let rows: [ExactRow]
  static let format: DateComponentsFormatter = {
    let f = DateComponentsFormatter()
    f.allowedUnits = [.hour, .minute]
    f.unitsStyle = .abbreviated
    f.zeroFormattingBehavior = .dropLeading
    return f
  }()
  var body: some View {
    VStack(spacing: 12) {
      ForEach(rows) { r in
        HStack {
          Text(r.name).font(.body.weight(.semibold))
          Spacer()
          Text(Self.format.string(from: r.seconds) ?? "0m").font(.body.monospacedDigit().weight(.semibold))
        }
      }
    }
    .padding(.horizontal, 16)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}
