/// The script and names used to write a date.
public enum DateLanguage: String, CaseIterable, Sendable {
  case nepali
  case english

  public func monthName(_ month: Int) -> String {
    let names =
      switch self {
      case .nepali:
        [
          "वैशाख", "जेठ", "असार", "साउन", "भदौ", "असोज",
          "कात्तिक", "मंसिर", "पुस", "माघ", "फागुन", "चैत",
        ]
      case .english:
        [
          "Baisakh", "Jestha", "Ashadh", "Shrawan", "Bhadra", "Ashwin",
          "Kartik", "Mangsir", "Poush", "Magh", "Falgun", "Chaitra",
        ]
      }
    return names[month - 1]
  }

  /// Nepali month names are already short and have no standard abbreviation.
  public func shortMonthName(_ month: Int) -> String {
    switch self {
    case .nepali: monthName(month)
    case .english: String(monthName(month).prefix(3))
    }
  }

  public func weekdayName(_ weekday: Weekday) -> String {
    switch self {
    case .nepali:
      shortWeekdayName(weekday) + "बार"
    case .english:
      [
        "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday",
      ][weekday.rawValue]
    }
  }

  public func shortWeekdayName(_ weekday: Weekday) -> String {
    switch self {
    case .nepali: ["आइत", "सोम", "मङ्गल", "बुध", "बिही", "शुक्र", "शनि"][weekday.rawValue]
    case .english: String(weekdayName(weekday).prefix(3))
    }
  }

  /// Writes `value` in this language's digits, padded with zeros to `width`.
  public func number(_ value: Int, width: Int = 1) -> String {
    let digits = String(value)
    let padded = String(repeating: "0", count: max(0, width - digits.count)) + digits
    guard self == .nepali else { return padded }
    return String(padded.map { $0.wholeNumberValue.map { Self.nepaliDigits[$0] } ?? $0 })
  }

  private static let nepaliDigits = Array("०१२३४५६७८९")
}
