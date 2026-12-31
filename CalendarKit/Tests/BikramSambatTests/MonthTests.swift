import Testing

@testable import BikramSambat

@Suite("Month grid: happy cases")
struct MonthHappyTests {
  @Test("Days land under the right weekday")
  func placement() throws {
    // 1 Paush 2083 is a Wednesday.
    let month = try #require(BSMonth(year: 2083, month: 9))
    let sundayFirst = month.weeks(startingOn: .sunday)
    #expect(sundayFirst[0].firstIndex { $0 != nil } == 3)
    let mondayFirst = month.weeks(startingOn: .monday)
    #expect(mondayFirst[0].firstIndex { $0 != nil } == 2)
  }

  @Test("Navigation crosses the new year")
  func newYear() throws {
    let chaitra = try #require(BSMonth(year: 2083, month: 12))
    let baishakh = try #require(BSMonth(year: 2084, month: 1))
    #expect(chaitra.next == baishakh)
    #expect(baishakh.previous == chaitra)
  }
}

@Suite("Month grid: angry cases")
struct MonthAngryTests {
  @Test("Every month fits six full weeks and loses no days", arguments: Weekday.allCases)
  func everyMonthFits(first: Weekday) {
    var month: BSMonth? = .first
    while let current = month {
      let weeks = current.weeks(startingOn: first)
      #expect(weeks.count == 6)
      #expect(weeks.allSatisfy { $0.count == 7 })
      #expect(weeks.joined().compactMap { $0 } == current.days)
      month = current.next
    }
  }

  @Test("Navigation stops at both ends")
  func ends() {
    #expect(BSMonth.first.previous == nil)
    #expect(BSMonth.last.next == nil)
  }
}
