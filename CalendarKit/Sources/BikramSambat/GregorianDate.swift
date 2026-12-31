import Foundation

/// A Gregorian calendar day with no time or time zone attached.
public struct GregorianDate: Hashable, Sendable {
  public let year: Int
  public let month: Int
  public let day: Int

  /// Returns `nil` when the components don't name a real day.
  public init?(year: Int, month: Int, day: Int) {
    self.init(uncheckedYear: year, month: month, day: day)
    // The year is checked first so that the day arithmetic can't overflow.
    guard (1...9999).contains(year), (1...12).contains(month), (1...31).contains(day),
      GregorianDate(dayNumber: dayNumber) == self
    else { return nil }
  }

  /// The day that `date` falls on in `timeZone`.
  public init(_ date: Date, timeZone: TimeZone) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone
    let parts = calendar.dateComponents([.year, .month, .day], from: date)
    self.init(uncheckedYear: parts.year ?? 1, month: parts.month ?? 1, day: parts.day ?? 1)
  }

  private init(uncheckedYear year: Int, month: Int, day: Int) {
    self.year = year
    self.month = month
    self.day = day
  }
}

// Whole-day arithmetic keeps conversion independent of time zones and daylight saving.
// Algorithm: Howard Hinnant, "chrono-Compatible Low-Level Date Algorithms".
extension GregorianDate {
  /// Days since 1970-01-01.
  var dayNumber: Int {
    let shiftedYear = month <= 2 ? year - 1 : year
    let era = (shiftedYear >= 0 ? shiftedYear : shiftedYear - 399) / 400
    let yearOfEra = shiftedYear - era * 400
    let dayOfYear = (153 * (month + (month > 2 ? -3 : 9)) + 2) / 5 + day - 1
    let dayOfEra = yearOfEra * 365 + yearOfEra / 4 - yearOfEra / 100 + dayOfYear
    return era * 146_097 + dayOfEra - 719_468
  }

  init(dayNumber: Int) {
    let shifted = dayNumber + 719_468
    let era = (shifted >= 0 ? shifted : shifted - 146_096) / 146_097
    let dayOfEra = shifted - era * 146_097
    let yearOfEra = (dayOfEra - dayOfEra / 1_460 + dayOfEra / 36_524 - dayOfEra / 146_096) / 365
    let dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
    let shiftedMonth = (5 * dayOfYear + 2) / 153
    let month = shiftedMonth + (shiftedMonth < 10 ? 3 : -9)
    self.init(
      uncheckedYear: yearOfEra + era * 400 + (month <= 2 ? 1 : 0),
      month: month,
      day: dayOfYear - (153 * shiftedMonth + 2) / 5 + 1
    )
  }
}
