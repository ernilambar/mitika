import Testing

@testable import BikramSambat

private let date = BSDate(year: 2083, month: 9, day: 6)!  // Monday, 21 December 2026

@Suite("Date format: happy cases")
struct TemplateHappyTests {
  @Test(
    "Tokens render in both languages",
    arguments: [
      ("D MMMM YYYY", "6 Paush 2083", "६ पुष २०८३"),
      ("dddd, D MMMM", "Monday, 6 Paush", "सोमबार, ६ पुष"),
      ("ddd DD/MM/YY", "Mon 06/09/83", "सोम ०६/०९/८३"),
      ("YYYYMMDD", "20830906", "२०८३०९०६"),
      ("M.D", "9.6", "९.६"),
    ])
  func tokens(pattern: String, english: String, nepali: String) {
    let template = DateTemplate(pattern)
    #expect(template.string(from: date, language: .english) == english)
    #expect(template.string(from: date, language: .nepali) == nepali)
  }

  @Test("Bracketed text is kept as written")
  func literals() {
    let template = DateTemplate("[Day] D [गते], YYYY BS")
    #expect(template.string(from: date, language: .english) == "Day 6 गते, 2083 BS")
  }

  @Test("Presets all look different")
  func presets() {
    let results = DateTemplate.presets.map { $0.string(from: date, language: .english) }
    #expect(Set(results).count == results.count)
  }

  @Test("Day and month preset renders without the year")
  func dayMonthPreset() {
    let preset = DateTemplate("D MMMM")
    #expect(DateTemplate.presets.contains(preset))
    #expect(preset.string(from: date, language: .english) == "6 Paush")
    #expect(preset.string(from: date, language: .nepali) == "६ पुष")
  }
}

@Suite("Date format: angry cases")
struct TemplateAngryTests {
  @Test(
    "Blank results use the standard format",
    arguments: [
      "", "   ", "\n\n", "[]", "[ ]", "\u{200B}", "[\u{200B}\u{200D}]",
      "[\(String(repeating: " ", count: DateTemplate.maximumRenderedLength))]D",
    ])
  func blank(pattern: String) {
    #expect(DateTemplate(pattern).string(from: date, language: .english) == "6 Paush 2083")
  }

  @Test(
    "Malformed patterns stay readable",
    arguments: [
      ("[D", "[6"), ("D]", "6]"), ("[[D]]", "[D]"), ("YYYYY", "YYYYY"), ("D MMM", "6 MMM"),
      ("yyyy", "yyyy"),
      ("d dd", "d dd"), ("D\nM", "6 9"), ("🗓 D", "🗓 6"),
    ])
  func malformed(pattern: String, expected: String) {
    #expect(DateTemplate(pattern).string(from: date, language: .english) == expected)
  }

  @Test("Huge patterns are cut")
  func huge() {
    let template = DateTemplate(String(repeating: "x", count: 100_000))
    #expect(template.pattern.count == DateTemplate.maximumLength)
  }

  @Test("Long results are cut", arguments: DateLanguage.allCases)
  func longResult(language: DateLanguage) {
    let template = DateTemplate(String(repeating: "dddd ", count: 20))
    let result = template.string(from: date, language: language)
    #expect(result.count == DateTemplate.maximumRenderedLength)
  }
}
