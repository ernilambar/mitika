import BikramSambat
import Foundation
import Observation

/// User preferences, saved as they change. Unreadable saved values fall back to defaults.
@MainActor
@Observable
public final class SettingsStore {
  public var language: DateLanguage {
    didSet { defaults.set(language.rawValue, forKey: Key.language) }
  }

  /// Kept exactly as typed, so that editing in the settings window isn't disturbed.
  public var pattern: String {
    didSet { defaults.set(pattern, forKey: Key.pattern) }
  }

  public var firstWeekday: Weekday {
    didSet { defaults.set(firstWeekday.rawValue, forKey: Key.firstWeekday) }
  }

  public var showsGregorianDays: Bool {
    didSet { defaults.set(showsGregorianDays, forKey: Key.showsGregorianDays) }
  }

  @ObservationIgnored private let defaults: UserDefaults

  public init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    language = defaults.string(forKey: Key.language).flatMap(DateLanguage.init) ?? .nepali
    pattern = defaults.string(forKey: Key.pattern) ?? DateTemplate.standard.pattern
    firstWeekday =
      (defaults.object(forKey: Key.firstWeekday) as? Int).flatMap(Weekday.init) ?? .sunday
    showsGregorianDays = defaults.object(forKey: Key.showsGregorianDays) as? Bool ?? false
  }

  public var template: DateTemplate { DateTemplate(pattern) }

  enum Key {
    static let language = "language"
    static let pattern = "datePattern"
    static let firstWeekday = "firstWeekday"
    static let showsGregorianDays = "showsGregorianDays"
  }
}
