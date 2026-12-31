import BikramSambat
import Foundation
import Testing

@testable import CalendarFeature

/// An empty preferences domain that no other test shares, kept out of `~/Library/Preferences`.
func temporaryDefaults() -> UserDefaults {
  let file = FileManager.default.temporaryDirectory.appending(path: "test-\(UUID().uuidString)")
  return UserDefaults(suiteName: file.path)!
}

@MainActor
@Suite("Settings")
struct SettingsStoreTests {
  @Test("Happy: a first launch uses sensible defaults")
  func firstLaunch() {
    let settings = SettingsStore(defaults: temporaryDefaults())
    #expect(settings.language == .nepali)
    #expect(settings.template == .standard)
    #expect(settings.firstWeekday == .sunday)
    #expect(settings.showsGregorianDays)
  }

  @Test("Happy: changes survive a relaunch")
  func persistence() {
    let defaults = temporaryDefaults()
    let settings = SettingsStore(defaults: defaults)
    settings.language = .english
    settings.pattern = "YYYY-MM-DD"
    settings.firstWeekday = .monday
    settings.showsGregorianDays = false

    let relaunched = SettingsStore(defaults: defaults)
    #expect(relaunched.language == .english)
    #expect(relaunched.pattern == "YYYY-MM-DD")
    #expect(relaunched.firstWeekday == .monday)
    #expect(!relaunched.showsGregorianDays)
  }

  @Test("Angry: unknown saved values fall back to defaults")
  func unknownValues() {
    let defaults = temporaryDefaults()
    defaults.set("klingon", forKey: SettingsStore.Key.language)
    defaults.set(99, forKey: SettingsStore.Key.firstWeekday)

    let settings = SettingsStore(defaults: defaults)
    #expect(settings.language == .nepali)
    #expect(settings.firstWeekday == .sunday)
  }

  @Test("Angry: saved values of the wrong type fall back to defaults")
  func wrongTypes() {
    let defaults = temporaryDefaults()
    defaults.set(["not", "a", "string"], forKey: SettingsStore.Key.pattern)
    defaults.set("soon", forKey: SettingsStore.Key.firstWeekday)
    defaults.set("maybe", forKey: SettingsStore.Key.showsGregorianDays)

    let settings = SettingsStore(defaults: defaults)
    #expect(settings.template == .standard)
    #expect(settings.firstWeekday == .sunday)
    #expect(settings.showsGregorianDays)
  }
}
