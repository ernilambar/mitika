import AppKit
import SwiftUI

/// The About window, opened from the menu bar item's context menu.
@MainActor
final class AboutWindowController {
  private var window: NSWindow?
  private var hosting: NSHostingController<AboutView>?

  func show() {
    let window: NSWindow
    if let existing = self.window {
      window = existing
    } else {
      let hosting = NSHostingController(rootView: AboutView())
      hosting.sizingOptions = [.preferredContentSize]
      let created = NSWindow(contentViewController: hosting)
      created.title = "About \(AppInfo.name)"
      created.styleMask = [.titled, .closable]
      created.isReleasedWhenClosed = false
      created.center()
      self.hosting = hosting
      self.window = created
      window = created
    }
    // A menu bar app is never frontmost, so its windows would open behind other apps.
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
  }
}
