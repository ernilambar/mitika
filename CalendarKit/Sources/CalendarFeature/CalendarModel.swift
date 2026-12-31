import BikramSambat
import Foundation
import Observation

/// State behind the menu bar title and the month popup.
@MainActor
@Observable
public final class CalendarModel {
  public let settings: SettingsStore

  /// `nil` when the system clock is outside the supported range.
  public private(set) var today: BSDate?
  public private(set) var visibleMonth: BSMonth

  @ObservationIgnored private let timeZone: TimeZone
  @ObservationIgnored private let now: () -> Date

  public init(
    settings: SettingsStore,
    timeZone: TimeZone = .autoupdatingCurrent,
    now: @escaping () -> Date = { Date() }
  ) {
    self.settings = settings
    self.timeZone = timeZone
    self.now = now
    let today = BSDate(now(), timeZone: timeZone)
    self.today = today
    visibleMonth = today?.bsMonth ?? .last
  }

  public var menuBarTitle: String {
    guard let today else { return "BS —" }
    return settings.template.string(from: today, language: settings.language)
  }

  public var monthTitle: String {
    let language = settings.language
    return "\(language.monthName(visibleMonth.month)) \(language.number(visibleMonth.year))"
  }

  /// The Gregorian months that the visible month spans, such as `Dec 2026 – Jan 2027`.
  public var gregorianTitle: String {
    let days = visibleMonth.days
    let start = days[0].gregorian
    let end = days[days.count - 1].gregorian
    let startYear = start.year == end.year ? "" : " \(start.year)"
    return "\(Self.monthNames[start.month - 1])\(startYear) – "
      + "\(Self.monthNames[end.month - 1]) \(end.year)"
  }

  public var weekdays: [Weekday] { Weekday.week(startingOn: settings.firstWeekday) }
  public var weeks: [[BSDate?]] { visibleMonth.weeks(startingOn: settings.firstWeekday) }

  public var canShowPreviousMonth: Bool { visibleMonth.previous != nil }
  public var canShowNextMonth: Bool { visibleMonth.next != nil }

  public func showPreviousMonth() { visibleMonth = visibleMonth.previous ?? visibleMonth }
  public func showNextMonth() { visibleMonth = visibleMonth.next ?? visibleMonth }
  public func showToday() { visibleMonth = today?.bsMonth ?? visibleMonth }

  /// Rereads the clock. Follows a new month only if the user was viewing the current one.
  public func refresh() {
    let wasShowingCurrentMonth = today?.bsMonth == visibleMonth
    today = BSDate(now(), timeZone: timeZone)
    if wasShowingCurrentMonth { showToday() }
  }

  private static let monthNames = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
  ]
}
