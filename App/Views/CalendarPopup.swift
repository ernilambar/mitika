import AppKit
import BikramSambat
import CalendarFeature
import SwiftUI

struct CalendarPopup: View {
  let model: CalendarModel
  @Environment(\.openSettings) private var openSettings

  var body: some View {
    VStack(spacing: 12) {
      header
      MonthGrid(model: model)
      Divider()
      footer
    }
    .padding(14)
    .frame(width: 308)
    // This view can outlive a single opening of the popup, so `onAppear` isn't a reliable reset.
    .onReceive(NotificationCenter.default.publisher(for: NSWindow.didResignKeyNotification)) { _ in
      model.showToday()
    }
    // Catches a day change that the clock notifications missed.
    .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
      model.refresh()
    }
  }

  private var header: some View {
    HStack {
      VStack(alignment: .leading, spacing: 2) {
        Text(model.monthTitle)
          .font(.title3.weight(.semibold))
        Text(model.gregorianTitle)
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      Spacer()
      Button("Previous month", systemImage: "chevron.left", action: model.showPreviousMonth)
        .keyboardShortcut(.leftArrow, modifiers: [])
        .disabled(!model.canShowPreviousMonth)
      Button("Next month", systemImage: "chevron.right", action: model.showNextMonth)
        .keyboardShortcut(.rightArrow, modifiers: [])
        .disabled(!model.canShowNextMonth)
    }
    .labelStyle(.iconOnly)
    .buttonStyle(.borderless)
  }

  private var footer: some View {
    HStack {
      Button("Today", action: model.showToday)
        .keyboardShortcut("t")
        .disabled(model.today == nil || model.today?.bsMonth == model.visibleMonth)
      Spacer()
      Button("Settings", systemImage: "gearshape") {
        // A menu bar app is never frontmost, so its settings would open behind other windows.
        NSApp.activate(ignoringOtherApps: true)
        openSettings()
      }
      .keyboardShortcut(",")
      Button("Quit", systemImage: "power") { NSApp.terminate(nil) }
        .keyboardShortcut("q")
    }
    .labelStyle(.iconOnly)
    .buttonStyle(.borderless)
  }
}
