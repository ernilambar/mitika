import BikramSambat
import CalendarFeature
import SwiftUI

struct SettingsView: View {
  @Bindable var settings: SettingsStore
  let today: BSDate?

  var body: some View {
    Form {
      Section {
        Picker("Language", selection: $settings.language) {
          Text("नेपाली").tag(DateLanguage.nepali)
          Text("English").tag(DateLanguage.english)
        }
        .pickerStyle(.segmented)
      }

      Section("Menu bar date") {
        LabeledContent("Format") {
          HStack {
            TextField(
              "Format", text: $settings.pattern, prompt: Text(DateTemplate.standard.pattern)
            )
            .labelsHidden()
            .textFieldStyle(.roundedBorder)
            Menu("Presets") {
              ForEach(DateTemplate.presets, id: \.self) { preset in
                Button(preview(preset)) { settings.pattern = preset.pattern }
              }
            }
            .fixedSize()
          }
        }
        LabeledContent("Preview", value: preview(settings.template))

        DisclosureGroup("Format codes") {
          ForEach(DateTemplate.Token.allCases, id: \.self) { token in
            LabeledContent {
              Text(token.value(for: sampleDate, in: settings.language))
            } label: {
              Text(token.rawValue).monospaced()
            }
          }
          Text("Put words in [square brackets] to keep them as written.")
            .font(.caption)
            .foregroundStyle(.secondary)
        }
      }

      Section("Calendar") {
        Picker("Week starts on", selection: $settings.firstWeekday) {
          Text("Sunday").tag(Weekday.sunday)
          Text("Monday").tag(Weekday.monday)
        }
        Toggle("Show Gregorian days", isOn: $settings.showsGregorianDays)
      }

      Section("General") {
        LoginItemToggle()
      }
    }
    .formStyle(.grouped)
    .frame(width: 460, height: 500)
  }

  private var sampleDate: BSDate { today ?? BSMonth.last.days[0] }

  private func preview(_ template: DateTemplate) -> String {
    template.string(from: sampleDate, language: settings.language)
  }
}

private struct LoginItemToggle: View {
  @Environment(\.appearsActive) private var appearsActive
  @State private var isEnabled = LoginItem.isEnabled
  @State private var needsApproval = LoginItem.needsApproval
  @State private var errorMessage: String?

  var body: some View {
    Toggle("Open at login", isOn: Binding(get: { isEnabled }, set: { setEnabled($0) }))
      // The user can change this in System Settings while our window is open.
      .onChange(of: appearsActive) { reload() }

    if needsApproval {
      LabeledContent("Needs your approval in System Settings") {
        Button("Open…", action: LoginItem.openSystemSettings)
      }
    }
    if let errorMessage {
      Text(errorMessage)
        .font(.caption)
        .foregroundStyle(.red)
    }
  }

  private func setEnabled(_ enabled: Bool) {
    errorMessage = nil
    do {
      try LoginItem.setEnabled(enabled)
    } catch {
      errorMessage = error.localizedDescription
    }
    reload()
  }

  private func reload() {
    isEnabled = LoginItem.isEnabled
    needsApproval = LoginItem.needsApproval
  }
}
