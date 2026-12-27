import FamilyControls
import ManagedSettings
import ManagedSettingsUI
import UIKit

/// The calm screen in front of a blocked app.
final class ShieldLook: ShieldConfigurationDataSource {
  private func look(_ matches: (FamilyActivitySelection) -> Bool) -> ShieldConfiguration {
    // A block that has run out is removed the moment somebody meets it.
    ScreenShared.applyShields()
    let plan = ScreenShared.plan, s = ScreenShared.state
    let group = plan.groups.first { ScreenShared.selection($0.id).map(matches) ?? false }
    let reason: String
    if s.focus != nil {
      reason = "focus"
    } else if let p = plan.periods.first(where: { s.periods[$0.id] != nil }) {
      reason = p.id.hasPrefix("windDown") ? "windDown" : (p.id.hasPrefix("morning") ? "morning" : "custom")
    } else {
      reason = "limit"
    }
    let ink = UIColor(red: 0.949, green: 0.957, blue: 0.973, alpha: 1), soft = UIColor(red: 0.69, green: 0.725, blue: 0.8, alpha: 1)
    let night = UIColor(red: 0.059, green: 0.078, blue: 0.133, alpha: 1), orange = UIColor(red: 1, green: 0.541, blue: 0.298, alpha: 1)
    let body = [ScreenShared.text("shield.\(reason)", ["name": group?.name ?? ""]), plan.texts["swap"] ?? ""].filter { !$0.isEmpty }
    return ShieldConfiguration(
      backgroundBlurStyle: nil,
      backgroundColor: night,
      icon: UIImage(systemName: reason == "windDown" ? "moon.stars.fill" : "leaf.fill")?
        .withTintColor(orange, renderingMode: .alwaysOriginal)
        .applyingSymbolConfiguration(.init(pointSize: 54)),
      title: .init(text: ScreenShared.text("shield.title.\(reason)"), color: ink),
      subtitle: .init(text: body.joined(separator: "\n\n"), color: soft),
      primaryButtonLabel: .init(text: ScreenShared.text("shield.close"), color: UIColor(red: 0.141, green: 0.078, blue: 0.039, alpha: 1)),
      primaryButtonBackgroundColor: orange,
      secondaryButtonLabel: .init(text: ScreenShared.text("shield.need"), color: soft))
  }

  override func configuration(shielding application: Application) -> ShieldConfiguration {
    look { s in application.token.map(s.applicationTokens.contains) ?? false }
  }
  override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
    look { s in category.token.map(s.categoryTokens.contains) ?? false }
  }
  override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
    look { s in webDomain.token.map(s.webDomainTokens.contains) ?? false }
  }
  override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
    look { s in category.token.map(s.categoryTokens.contains) ?? false }
  }
}
