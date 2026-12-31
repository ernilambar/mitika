import Foundation
import Testing

@testable import BikramSambat

private let kathmandu = TimeZone(identifier: "Asia/Kathmandu")!

@Suite("Conversion: happy cases")
struct ConversionHappyTests {
  @Test(
    "Known dates convert both ways",
    arguments: [
      ((2000, 1, 1), (1943, 4, 14)),
      ((2007, 11, 7), (1951, 2, 18)),  // Democracy Day
      ((2017, 9, 1), (1960, 12, 15)),  // Royal coup
      ((2019, 9, 1), (1962, 12, 16)),  // Panchayat constitution
      ((2046, 12, 26), (1990, 4, 8)),  // Multiparty democracy restored
      ((2047, 7, 23), (1990, 11, 9)),  // 1990 constitution
      ((2058, 2, 19), (2001, 6, 1)),  // Royal massacre
      ((2063, 1, 11), (2006, 4, 24)),  // Loktantra Day
      ((2065, 2, 15), (2008, 5, 28)),  // Republic declared
      ((2072, 1, 12), (2015, 4, 25)),  // Gorkha earthquake
      ((2072, 6, 3), (2015, 9, 20)),  // Constitution of Nepal
      ((2080, 1, 1), (2023, 4, 14)),
      ((2081, 1, 1), (2024, 4, 13)),
      ((2082, 1, 1), (2025, 4, 14)),
      ((2083, 1, 1), (2026, 4, 14)),
      ((2083, 2, 15), (2026, 5, 29)),
      ((2083, 5, 29), (2026, 9, 14)),
      ((2083, 9, 1), (2026, 12, 16)),
      ((2083, 9, 16), (2026, 12, 31)),
    ])
  func knownDates(bs: (Int, Int, Int), ad: (Int, Int, Int)) throws {
    let bsDate = try #require(BSDate(year: bs.0, month: bs.1, day: bs.2))
    let adDate = try #require(GregorianDate(year: ad.0, month: ad.1, day: ad.2))
    #expect(bsDate.gregorian == adDate)
    #expect(BSDate(adDate) == bsDate)
  }

  @Test("Every supported day round-trips, in order, with no gap in the weekdays")
  func everyDay() throws {
    var expected = GregorianDate(year: 1943, month: 4, day: 14)!.dayNumber
    var weekday = Weekday.wednesday.rawValue
    var month: BSMonth? = .first
    while let current = month {
      for day in current.days {
        try #require(day.gregorian.dayNumber == expected)
        try #require(BSDate(day.gregorian) == day)
        try #require(day.weekday.rawValue == weekday)
        expected += 1
        weekday = (weekday + 1) % 7
      }
      month = current.next
    }
  }

  @Test("The day changes at midnight in the given time zone")
  func midnight() {
    let lastSecond = ISO8601DateFormatter().date(from: "2026-12-31T18:14:59Z")!
    #expect(BSDate(lastSecond, timeZone: kathmandu) == BSDate(year: 2083, month: 9, day: 16))
    #expect(
      BSDate(lastSecond.addingTimeInterval(1), timeZone: kathmandu)
        == BSDate(year: 2083, month: 9, day: 17))
  }
}

@Suite("Conversion: angry cases")
struct ConversionAngryTests {
  @Test(
    "Impossible BS dates are rejected",
    arguments: [
      (2083, 0, 1), (2083, 13, 1), (2083, 1, 0), (2083, 1, 32), (2083, 1, -5),
      (1999, 12, 30), (2091, 1, 1), (Int.max, 1, 1), (Int.min, 1, 1), (2083, Int.max, 1),
    ])
  func impossibleBS(year: Int, month: Int, day: Int) {
    #expect(BSDate(year: year, month: month, day: day) == nil)
  }

  @Test(
    "Impossible Gregorian dates are rejected",
    arguments: [
      (2026, 2, 29), (2100, 2, 29), (2026, 4, 31), (2026, 0, 1), (2026, 13, 1),
      (Int.max, 1, 1), (Int.min, 1, 1), (0, 1, 1), (10_000, 1, 1),
    ])
  func impossibleGregorian(year: Int, month: Int, day: Int) {
    #expect(GregorianDate(year: year, month: month, day: day) == nil)
  }

  @Test("Days just outside the supported range are rejected")
  func outsideRange() throws {
    #expect(BSDate(GregorianDate(year: 1943, month: 4, day: 13)!) == nil)
    let lastDay = try #require(BSMonth.last.days.last)
    #expect(BSDate(lastDay.gregorian) == lastDay)
    #expect(BSDate(GregorianDate(dayNumber: lastDay.gregorian.dayNumber + 1)) == nil)
  }

  @Test(
    "Extreme clocks don't crash",
    arguments: [
      Date.distantPast, Date.distantFuture,
      Date(timeIntervalSince1970: .greatestFiniteMagnitude),
      Date(timeIntervalSince1970: -.greatestFiniteMagnitude),
    ])
  func extremeClocks(date: Date) {
    #expect(BSDate(date, timeZone: kathmandu) == nil)
  }

  @Test("Every row of the month table is plausible")
  func table() {
    for (index, months) in MonthLengths.table.enumerated() {
      let year = MonthLengths.firstYear + index
      #expect(months.count == 12, "\(year)")
      #expect(months.allSatisfy { (29...32).contains($0) }, "\(year)")
      #expect((365...366).contains(months.reduce(0, +)), "\(year)")
    }
  }
}
