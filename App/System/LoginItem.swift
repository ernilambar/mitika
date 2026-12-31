import ServiceManagement

/// Opens the app at login. macOS owns this setting, so it is read back and never cached.
@MainActor
enum LoginItem {
  static var isEnabled: Bool { SMAppService.mainApp.status == .enabled }
  static var needsApproval: Bool { SMAppService.mainApp.status == .requiresApproval }

  static func setEnabled(_ enabled: Bool) throws {
    if enabled {
      try SMAppService.mainApp.register()
    } else {
      try SMAppService.mainApp.unregister()
    }
  }

  static func openSystemSettings() {
    SMAppService.openSystemSettingsLoginItems()
  }
}
