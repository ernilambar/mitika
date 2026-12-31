import Testing

@testable import BikramSambat

private let date = BSDate(year: 2083, month: 9, day: 6)!  // Monday, 21 December 2026

@Suite("Date format: happy cases")
struct TemplateHappyTests {
  @Test(
    "Tokens render in both languages",
    arguments: [
      ("D MMMM YYYY", "6 Poush 2083", "६ पुस २०८३"),
      ("dddd, D MMM", "Monday, 6 Pou", "सोमबार, ६ पुस"),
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
}

@Suite("Date format: angry cases")
struct TemplateAngryTests {
  @Test("Blank results use the standard format", arguments: ["", "   ", "\n\n", "[]", "[ ]"])
  func blank(pattern: String) {
    #expect(DateTemplate(pattern).string(from: date, language: .english) == "6 Poush 2083")
  }

  @Test(
    "Malformed patterns stay readable",
    arguments: [
      ("[D", "[6"), ("D]", "6]"), ("[[D]]", "[D]"), ("YYYYY", "YYYYY"), ("yyyy", "yyyy"),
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
}
