import FamilyControls
import ManagedSettings

/// "Close" leaves the app. "I need it" leaves it too and offers the short pause in Apogee, which can open it again.
final class ShieldButtons: ShieldActionDelegate {
  private func answer(
    _ action: ShieldAction, _ done: @escaping (ShieldActionResponse) -> Void, _ matches: (FamilyActivitySelection) -> Bool
  ) {
    guard action == .secondaryButtonPressed else { return done(.close) }
    let group = ScreenShared.plan.groups.first { ScreenShared.selection($0.id).map(matches) ?? false }
    guard let group else {
      // Unknown to the current plan: a leftover. Never keep someone out because of it.
      ScreenShared.applyShields()
      return done(.defer)
    }
    ScreenShared.change {
      $0.pendingPass = group.id
      $0.pendingAt = nowMs()
    }
    ScreenShared.notify("pass", title: ScreenShared.text("pass.title"), body: ScreenShared.text("pass.body"), path: "/pass?group=\(group.id)")
    done(.close)
  }

  override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
    answer(action, completionHandler) { $0.applicationTokens.contains(application) }
  }
  override func handle(action: ShieldAction, for webDomain: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
    answer(action, completionHandler) { $0.webDomainTokens.contains(webDomain) }
  }
  override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
    answer(action, completionHandler) { $0.categoryTokens.contains(category) }
  }
}
