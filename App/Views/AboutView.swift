import SwiftUI

/// The About window content, opened from the menu bar item's context menu.
struct AboutView: View {
  var body: some View {
    VStack(spacing: 20) {
      Image(nsImage: NSApplication.shared.applicationIconImage)
        .resizable()
        .frame(width: 96, height: 96)

      VStack(spacing: 4) {
        Text(AppInfo.name)
          .font(.title2.weight(.semibold))
        if let versionText {
          versionText
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
      }

      VStack(spacing: 4) {
        linkRow("Website", url: AppInfo.homePageURL)
        linkRow("Author", url: AppInfo.authorURL, label: AppInfo.authorName)
      }

      if let copyright = AppInfo.copyright, !copyright.isEmpty {
        Text(copyright)
          .font(.caption)
          .foregroundStyle(.secondary)
          .multilineTextAlignment(.center)
      }
    }
    .padding(24)
    .frame(width: 300)
  }

  private func linkRow(_ title: String, url: URL, label: String? = nil) -> some View {
    HStack(spacing: 4) {
      Text("\(title):")
        .foregroundStyle(.secondary)
      Link(label ?? displayText(for: url), destination: url)
    }
  }

  /// Links read better without the scheme, e.g. "github.com/ernilambar/mitika".
  private func displayText(for url: URL) -> String {
    guard let host = url.host() else { return url.absoluteString }
    return host + url.path()
  }

  private var versionText: Text? {
    guard let version = AppInfo.version, !version.isEmpty else { return nil }
    if let build = AppInfo.build, !build.isEmpty {
      return Text("Version \(version) (\(build))")
    }
    return Text("Version \(version)")
  }
}
