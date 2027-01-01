import AppKit
import CalendarFeature
import Observation
import SwiftUI

/// Owns the menu bar item: left click shows the calendar popup, right click shows the menu.
@MainActor
final class StatusItemController: NSObject {
  private let model: CalendarModel
  private let statusItem: NSStatusItem
  private let settingsWindowController = SettingsWindowController()
  private let aboutWindowController = AboutWindowController()
  private var popupPanel: NSPanel?
  private var lastDismissal = Date.distantPast

  init(model: CalendarModel) {
    self.model = model
    statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    super.init()
    configureButton()
    updateTitle()
    observeTitle()
  }

  @objc func showSettings(_ sender: Any?) {
    settingsWindowController.show(model: model)
  }

  @objc func showAbout(_ sender: Any?) {
    aboutWindowController.show()
  }

  private func configureButton() {
    guard let button = statusItem.button else { return }
    button.target = self
    button.action = #selector(handleClick(_:))
    button.sendAction(on: [.leftMouseDown, .rightMouseDown])
  }

  private func updateTitle() {
    statusItem.button?.title = model.menuBarTitle
  }

  private func observeTitle() {
    withObservationTracking {
      _ = model.menuBarTitle
    } onChange: { [weak self] in
      Task { @MainActor [weak self] in
        guard let self else { return }
        self.updateTitle()
        self.observeTitle()
      }
    }
  }

  @objc private func handleClick(_ sender: Any?) {
    guard let event = NSApp.currentEvent else { return }
    if event.type == .rightMouseDown || event.modifierFlags.contains(.control) {
      showMenu()
    } else {
      togglePopup()
    }
  }

  private func showMenu() {
    hidePopup()
    let menu = makeMenu()
    // The menu is attached only while it is open, so a left click still reaches `handleClick`.
    statusItem.menu = menu
    statusItem.button?.performClick(nil)
    statusItem.menu = nil
  }

  private func makeMenu() -> NSMenu {
    let menu = NSMenu()
    let aboutItem = NSMenuItem(
      title: "About \(AppInfo.name)", action: #selector(showAbout(_:)), keyEquivalent: "")
    aboutItem.target = self
    menu.addItem(aboutItem)
    menu.addItem(.separator())
    let settingsItem = NSMenuItem(
      title: "Settings…", action: #selector(showSettings(_:)), keyEquivalent: ",")
    settingsItem.target = self
    menu.addItem(settingsItem)
    menu.addItem(.separator())
    menu.addItem(
      withTitle: "Quit \(AppInfo.name)",
      action: #selector(NSApplication.terminate(_:)),
      keyEquivalent: "q")
    return menu
  }

  private func togglePopup() {
    if let popupPanel, popupPanel.isVisible {
      hidePopup()
      return
    }
    // Clicking the status item can resign key first, which hides the popup before this click lands.
    if Date().timeIntervalSince(lastDismissal) < 0.25 { return }
    showPopup()
  }

  private func showPopup() {
    let panel = popupPanel ?? makePopupPanel()
    popupPanel = panel
    panel.setContentSize(panel.contentView?.fittingSize ?? panel.frame.size)
    position(panel)
    panel.makeKeyAndOrderFront(nil)
  }

  private func hidePopup() {
    popupPanel?.orderOut(nil)
  }

  private func makePopupPanel() -> NSPanel {
    let root = CalendarPopup(model: model)
      .background(PopupBackground())
      .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    let hosting = NSHostingView(rootView: root)
    let panel = PopupPanel(
      contentRect: NSRect(origin: .zero, size: hosting.fittingSize),
      styleMask: [.borderless, .nonactivatingPanel],
      backing: .buffered,
      defer: false
    )
    panel.contentView = hosting
    panel.isFloatingPanel = true
    panel.level = .statusBar
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = true
    panel.isReleasedWhenClosed = false
    panel.collectionBehavior = [.transient, .ignoresCycle]
    NotificationCenter.default.addObserver(
      forName: NSWindow.didResignKeyNotification, object: panel, queue: .main
    ) { [weak self] _ in
      Task { @MainActor [weak self] in
        guard let self else { return }
        self.lastDismissal = Date()
        self.hidePopup()
      }
    }
    return panel
  }

  private func position(_ panel: NSPanel) {
    guard let button = statusItem.button, let window = button.window else { return }
    let buttonFrame = window.convertToScreen(button.convert(button.bounds, to: nil))
    var origin = NSPoint(
      x: buttonFrame.midX - panel.frame.width / 2,
      y: buttonFrame.minY - panel.frame.height - 4)
    if let visible = (window.screen ?? NSScreen.main)?.visibleFrame {
      origin.x = min(max(origin.x, visible.minX + 4), visible.maxX - panel.frame.width - 4)
      origin.y = max(origin.y, visible.minY + 4)
    }
    panel.setFrameOrigin(origin)
  }
}

/// Popover-style material behind the borderless popup window.
private struct PopupBackground: NSViewRepresentable {
  func makeNSView(context: Context) -> NSVisualEffectView {
    let view = NSVisualEffectView()
    view.material = .popover
    view.blendingMode = .behindWindow
    view.state = .active
    return view
  }

  func updateNSView(_ view: NSVisualEffectView, context: Context) {}
}

/// A borderless panel that can still take key focus, so the popup's shortcuts work.
private final class PopupPanel: NSPanel {
  override var canBecomeKey: Bool { true }
  override var canBecomeMain: Bool { false }
}
