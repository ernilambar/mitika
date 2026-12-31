import CalendarFeature
import SwiftUI

@main
struct CalendarApp: App {
  @State private var model: CalendarModel
  private let clockObserver: ClockObserver

  init() {
    let model = CalendarModel(settings: SettingsStore())
    _model = State(initialValue: model)
    clockObserver = ClockObserver { [weak model] in model?.refresh() }
  }

  var body: some Scene {
    MenuBarExtra {
      CalendarPopup(model: model)
    } label: {
      Text(model.menuBarTitle)
    }
    .menuBarExtraStyle(.window)

    Settings {
      SettingsView(settings: model.settings, today: model.today)
    }
  }
}
