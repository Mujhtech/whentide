import AppKit
import SwiftUI

struct AboutWhentideButton: View {
    var body: some View {
        Button("About Whentide") { AboutWhentideWindow.show() }
    }
}

@MainActor
private enum AboutWhentideWindow {
    static let window: NSWindow = {
        let content = NSHostingView(rootView: AboutWhentideView())
        let window = NSWindow(contentRect: NSRect(origin: .zero, size: content.fittingSize),
                              styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = "About Whentide"
        window.contentView = content
        window.isReleasedWhenClosed = false
        window.center()
        return window
    }()

    static func show() {
        if window.isMiniaturized { window.deminiaturize(nil) }
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }
}

private struct AboutWhentideView: View {
    private var version: String {
        let info = Bundle.main.infoDictionary
        let release = info?["CFBundleShortVersionString"] as? String
        let build = info?["CFBundleVersion"] as? String
        switch (release, build) {
        case let (release?, build?): return "Version \(release) (\(build))"
        case let (release?, nil): return "Version \(release)"
        case let (nil, build?): return "Build \(build)"
        default: return ""
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .leading) {
                CoastArtwork(daylight: true)
                HStack(spacing: 8) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 57, height: 57)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Whentide")
                            .font(.system(size: 27, weight: .medium, design: .serif))
                            .tracking(-0.9)
                            .accessibilityAddTraits(.isHeader)
                        Text(verbatim: version)
                            .font(.system(size: 11, design: .monospaced))
                            .textSelection(.enabled)
                    }
                    .foregroundStyle(TideInk.cream)
                }
                .padding(.leading, 9)
            }
            .frame(height: 106)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            Text("Follow the time in your favorite cities, group clocks into workspaces, and set reminders in any time zone.")
                .font(.system(size: 13))
                .foregroundStyle(TideInk.text)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 13)
            Divider()
            Link(destination: URL(string: "https://github.com/Mujhtech/whentide")!) {
                HStack(spacing: 5) {
                    Text("View on GitHub")
                    Image(systemName: "arrow.up.right").font(.system(size: 10, weight: .semibold))
                }
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(TideInk.teal)
            .padding(.top, 11)
        }
        .padding(16)
        .frame(width: 360)
        .fixedSize(horizontal: false, vertical: true)
    }
}
