/// A month in a supported Bikram Sambat year.
public struct BSMonth: Hashable, Sendable {
  public let year: Int
  public let month: Int

  public init?(year: Int, month: Int) {
    guard BSDate.supportedYears.contains(year), (1...12).contains(month) else { return nil }
    self.year = year
    self.month = month
  }

  public static let first = BSMonth(year: BSDate.supportedYears.lowerBound, month: 1)!
  public static let last = BSMonth(year: BSDate.supportedYears.upperBound, month: 12)!

  public var numberOfDays: Int {
    MonthLengths.table[year - MonthLengths.firstYear][month - 1]
  }

  public var days: [BSDate] {
    (1...numberOfDays).map { BSDate(year: year, month: month, day: $0)! }
  }

  public var next: BSMonth? {
    month == 12 ? BSMonth(year: year + 1, month: 1) : BSMonth(year: year, month: month + 1)
  }

  public var previous: BSMonth? {
    month == 1 ? BSMonth(year: year - 1, month: 12) : BSMonth(year: year, month: month - 1)
  }

  /// Six rows of seven slots. Slots outside the month are `nil`.
  ///
  /// The row count is fixed so that the popup keeps its height between months.
  public func weeks(startingOn firstWeekday: Weekday) -> [[BSDate?]] {
    let days = days
    let leading = (days[0].weekday.rawValue - firstWeekday.rawValue + 7) % 7
    var slots: [BSDate?] = Array(repeating: nil, count: leading) + days
    slots += Array(repeating: nil, count: 42 - slots.count)
    return stride(from: 0, to: 42, by: 7).map { Array(slots[$0..<$0 + 7]) }
  }
}
