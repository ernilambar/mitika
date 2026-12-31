import Foundation

/// A user-written date pattern such as `ddd, D MMMM YYYY`.
///
/// Text in square brackets, and any letters that aren't a token, are kept as written.
public struct DateTemplate: Hashable, Sendable {
  public enum Token: String, CaseIterable, Sendable {
    case year = "YYYY"
    case shortYear = "YY"
    case monthName = "MMMM"
    case paddedMonth = "MM"
    case month = "M"
    case paddedDay = "DD"
    case day = "D"
    case weekdayName = "dddd"
    case shortWeekdayName = "ddd"
  }

  public static let maximumLength = 64
  /// A wider menu bar title risks being hidden by macOS, which would leave nothing to click.
  public static let maximumRenderedLength = 40
  public static let standard = DateTemplate("D MMMM YYYY")

  public static let presets = [
    standard,
    DateTemplate("D MMMM"),
    DateTemplate("ddd, D MMMM"),
    DateTemplate("dddd, D MMMM YYYY"),
    DateTemplate("YYYY-MM-DD"),
    DateTemplate("YYYY/MM/DD"),
    DateTemplate("DD/MM/YY"),
  ]

  public let pattern: String

  /// Line breaks become spaces and long patterns are cut, because the menu bar is one short line.
  public init(_ pattern: String) {
    let singleLine = pattern.split(whereSeparator: \.isNewline).joined(separator: " ")
    self.pattern = String(singleLine.prefix(Self.maximumLength))
  }

  /// Never returns blank text, which would leave nothing to click in the menu bar.
  public func string(from date: BSDate, language: DateLanguage) -> String {
    let result = String(render(date, language).prefix(Self.maximumRenderedLength))
    // Whitespace alone isn't enough to check: zero-width characters are invisible too.
    let isVisible = result.contains {
      $0.isLetter || $0.isNumber || $0.isSymbol || $0.isPunctuation
    }
    return isVisible ? result : Self.standard.render(date, language)
  }

  private func render(_ date: BSDate, _ language: DateLanguage) -> String {
    var output = ""
    var rest = pattern[...]

    while let character = rest.first {
      if character == "[", let end = rest.firstIndex(of: "]") {
        output += rest[rest.index(after: rest.startIndex)..<end]
        rest = rest[rest.index(after: end)...]
        continue
      }
      let run = rest.prefix { $0 == character }
      if let token = Token(rawValue: String(run)) {
        output += token.value(for: date, in: language)
      } else {
        output += run
      }
      rest = rest.dropFirst(run.count)
    }
    return output
  }
}

extension DateTemplate.Token {
  public func value(for date: BSDate, in language: DateLanguage) -> String {
    switch self {
    case .year: language.number(date.year)
    case .shortYear: language.number(date.year % 100, width: 2)
    case .monthName: language.monthName(date.month)
    case .paddedMonth: language.number(date.month, width: 2)
    case .month: language.number(date.month)
    case .paddedDay: language.number(date.day, width: 2)
    case .day: language.number(date.day)
    case .weekdayName: language.weekdayName(date.weekday)
    case .shortWeekdayName: language.shortWeekdayName(date.weekday)
    }
  }
}
