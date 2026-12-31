import AppKit
import Combine

/// Reports every event that can change which day it is, so that nothing has to poll.
@MainActor
final class ClockObserver {
  private var subscriptions: Set<AnyCancellable> = []

  init(onChange: @escaping @MainActor () -> Void) {
    let system = NotificationCenter.default
    let workspace = NSWorkspace.shared.notificationCenter
    let events = [
      system.publisher(for: .NSCalendarDayChanged),
      system.publisher(for: .NSSystemClockDidChange),
      system.publisher(for: .NSSystemTimeZoneDidChange),
      workspace.publisher(for: NSWorkspace.didWakeNotification),
    ]
    for event in events {
      // Some of these arrive on a background thread. Hop to the main queue before running
      // any closure, because closures written here are isolated to the main actor.
      event
        .receive(on: DispatchQueue.main)
        .sink { _ in onChange() }
        .store(in: &subscriptions)
    }
  }
}
