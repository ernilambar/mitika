import AppKit
import CalendarFeature
import SwiftUI

/// The settings window, opened from the menu bar item's context menu.
@MainActor
final class SettingsWindowController {
  private var window: NSWindow?
  private var hosting: NSHostingController<SettingsView>?

  func show(model: CalendarModel) {
    let window: NSWindow
    if let existing = self.window, let hosting {
      hosting.rootView = SettingsView(settings: model.settings, today: model.today)
      window = existing
    } else {
      let hosting = NSHostingController(
        rootView: SettingsView(settings: model.settings, today: model.today))
      hosting.sizingOptions = [.preferredContentSize]
      let created = NSWindow(contentViewController: hosting)
      created.title = "Settings"
      created.styleMask = [.titled, .closable]
      created.isReleasedWhenClosed = false
      created.center()
      self.hosting = hosting
      self.window = created
      window = created
    }
    // A menu bar app is never frontmost, so its settings would open behind other windows.
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
  }
}
