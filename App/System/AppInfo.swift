import Foundation

/// App metadata for the About window: build identity comes from Config/App.xcconfig.
enum AppInfo {
  // Project links, shown in the About window.
  static let homePageURL = URL(string: "https://github.com/ernilambar/mitika")!
  static let authorName = "Nilambar Sharma"
  static let authorURL = URL(string: "https://nilambar.net/")!

  /// The display name, falling back the same way menu titles need it.
  static var name: String {
    for key in ["CFBundleDisplayName", "CFBundleName"] {
      if let name = Bundle.main.object(forInfoDictionaryKey: key) as? String, !name.isEmpty {
        return name
      }
    }
    return ProcessInfo.processInfo.processName
  }

  static var version: String? {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
  }

  static var build: String? {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
  }

  static var copyright: String? {
    Bundle.main.object(forInfoDictionaryKey: "NSHumanReadableCopyright") as? String
  }
}
