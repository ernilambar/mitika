import BikramSambat
import Foundation
import Testing

@testable import CalendarFeature

@MainActor
private final class FakeClock {
  var date: Date
  init(_ text: String) { date = ISO8601DateFormatter().date(from: text)! }
}

@MainActor
private func makeModel(_ clock: FakeClock) -> CalendarModel {
  let settings = SettingsStore(defaults: temporaryDefaults())
  settings.language = .english
  return CalendarModel(
    settings: settings,
    timeZone: TimeZone(identifier: "Asia/Kathmandu")!,
    now: { clock.date }
  )
}

@MainActor
@Suite("Calendar model: happy cases")
struct CalendarModelHappyTests {
  @Test("Titles describe today and follow the settings")
  func titles() {
    let model = makeModel(FakeClock("2026-12-31T06:00:00Z"))
    #expect(model.menuBarTitle == "16 Poush 2083")
    #expect(model.monthTitle == "Poush 2083")
    #expect(model.gregorianTitle == "Dec 2026 – Jan 2027")

    model.settings.language = .nepali
    model.settings.pattern = "ddd, D MMMM"
    #expect(model.menuBarTitle == "बिही, १६ पुस")
    #expect(model.monthTitle == "पुस २०८३")
  }

  @Test("Months can be browsed and reset")
  func browsing() {
    let model = makeModel(FakeClock("2026-12-31T06:00:00Z"))
    model.showNextMonth()
    #expect(model.monthTitle == "Magh 2083")
    #expect(model.gregorianTitle == "Jan – Feb 2027")
    model.showPreviousMonth()
    model.showPreviousMonth()
    #expect(model.monthTitle == "Mangsir 2083")
    model.showToday()
    #expect(model.monthTitle == "Poush 2083")
  }

  @Test("A new month is followed at midnight")
  func rollover() {
    let clock = FakeClock("2027-01-14T18:14:59Z")
    let model = makeModel(clock)
    #expect(model.menuBarTitle == "30 Poush 2083")
    clock.date += 1
    model.refresh()
    #expect(model.menuBarTitle == "1 Magh 2083")
    #expect(model.monthTitle == "Magh 2083")
  }
}

@MainActor
@Suite("Calendar model: angry cases")
struct CalendarModelAngryTests {
  @Test("A day change doesn't move a month the user is browsing")
  func rolloverWhileBrowsing() {
    let clock = FakeClock("2027-01-14T18:14:59Z")
    let model = makeModel(clock)
    model.showPreviousMonth()
    clock.date += 1
    model.refresh()
    #expect(model.monthTitle == "Mangsir 2083")
  }

  @Test("A clock outside the range shows a placeholder, then recovers")
  func brokenClock() {
    let clock = FakeClock("1901-01-01T00:00:00Z")
    let model = makeModel(clock)
    #expect(model.today == nil)
    #expect(model.menuBarTitle == "BS —")
    model.showToday()
    #expect(model.weeks.count == 6)

    clock.date = FakeClock("2026-12-31T06:00:00Z").date
    model.refresh()
    model.showToday()
    #expect(model.monthTitle == "Poush 2083")
  }

  @Test("Browsing past the last month stays put")
  func pastTheEnd() {
    let model = makeModel(FakeClock("2034-04-01T06:00:00Z"))
    for _ in 0..<5 { model.showNextMonth() }
    #expect(model.visibleMonth == .last)
    #expect(!model.canShowNextMonth)
    #expect(model.canShowPreviousMonth)
  }
}
