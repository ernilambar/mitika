import Foundation

/// A valid Bikram Sambat calendar day.
public struct BSDate: Hashable, Sendable {
  public let year: Int
  public let month: Int
  public let day: Int

  /// Returns `nil` when the day doesn't exist or the year is outside `supportedYears`.
  public init?(year: Int, month: Int, day: Int) {
    guard let bsMonth = BSMonth(year: year, month: month),
      (1...bsMonth.numberOfDays).contains(day)
    else { return nil }
    self.year = year
    self.month = month
    self.day = day
  }

  /// Returns `nil` when the Gregorian day is outside the supported range.
  public init?(_ gregorian: GregorianDate) {
    var remaining = gregorian.dayNumber - Self.epochDayNumber
    guard remaining >= 0 else { return nil }

    for (yearIndex, months) in MonthLengths.table.enumerated() {
      let daysInYear = months.reduce(0, +)
      if remaining >= daysInYear {
        remaining -= daysInYear
        continue
      }
      for (monthIndex, length) in months.enumerated() {
        if remaining < length {
          self.init(
            year: MonthLengths.firstYear + yearIndex, month: monthIndex + 1, day: remaining + 1)
          return
        }
        remaining -= length
      }
    }
    return nil
  }

  /// The day that `date` falls on in `timeZone`.
  public init?(_ date: Date, timeZone: TimeZone) {
    self.init(GregorianDate(date, timeZone: timeZone))
  }

  public static let supportedYears =
    MonthLengths.firstYear...(MonthLengths.firstYear + MonthLengths.table.count - 1)

  /// 1 Baishakh 2000 BS is 14 April 1943.
  private static let epochDayNumber = GregorianDate(year: 1943, month: 4, day: 14)!.dayNumber

  public var gregorian: GregorianDate { GregorianDate(dayNumber: dayNumber) }

  public var weekday: Weekday {
    // Day zero, 1 January 1970, was a Thursday. The epoch is earlier, so wrap negatives.
    let index = (dayNumber + Weekday.thursday.rawValue) % 7
    return Weekday(rawValue: index < 0 ? index + 7 : index)!
  }

  public var bsMonth: BSMonth { BSMonth(year: year, month: month)! }

  private var dayNumber: Int {
    let yearIndex = year - MonthLengths.firstYear
    let earlierYears = MonthLengths.table[..<yearIndex].reduce(0) { $0 + $1.reduce(0, +) }
    let earlierMonths = MonthLengths.table[yearIndex][..<(month - 1)].reduce(0, +)
    return Self.epochDayNumber + earlierYears + earlierMonths + day - 1
  }
}

public enum Weekday: Int, CaseIterable, Sendable {
  case sunday, monday, tuesday, wednesday, thursday, friday, saturday

  /// All seven days in display order, starting with `first`.
  public static func week(startingOn first: Weekday) -> [Weekday] {
    Array(allCases[first.rawValue...] + allCases[..<first.rawValue])
  }
}
