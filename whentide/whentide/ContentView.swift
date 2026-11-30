import SwiftUI

struct ContentView: View {
    @AppStorage("whentide.uses24Hours") private var uses24Hours = false

    static let width: CGFloat = 424
    static let bodyHeight: CGFloat = 155

    var body: some View {
        // Let the native title bar own its height. The fixed layout only sizes the
        // content below it, so the last row ends at the window's actual bottom edge.
        page
            .frame(width: Self.width, height: Self.bodyHeight)
            .containerBackground(.thinMaterial, for: .window)
            .foregroundStyle(TideInk.text)
            .toolbar {
                if #available(macOS 26.0, *) {
                    ToolbarItem(placement: .principal) { wordmark }
                        .sharedBackgroundVisibility(.hidden)
                } else {
                    ToolbarItem(placement: .principal) { wordmark }
                }
                ToolbarItem(placement: .primaryAction) { options.menuIndicator(.hidden) }
            }
    }

    private var page: some View {
        TimelineView(.everyMinute) { timeline in
            LocalTimeCard(date: timeline.date, zone: .autoupdatingCurrent, uses24Hours: uses24Hours)
                .padding(.horizontal, 17)
                .padding(.bottom, 15)
        }
    }

    private var wordmark: some View {
        HStack(spacing: 7) {
            TideMark().frame(width: 21, height: 21)
            Text("Whentide")
                .font(.system(size: 20, weight: .medium, design: .serif))
                .tracking(-0.9)
                .foregroundStyle(TideInk.text)
        }
        .accessibilityElement(children: .combine)
    }

    private var options: some View {
        Menu {
            Toggle("24-hour time", isOn: $uses24Hours)
            Divider()
            Button("Quit Whentide") { NSApp.terminate(nil) }
                .keyboardShortcut("q", modifiers: .command)
        } label: {
            Image(systemName: "ellipsis").font(.system(size: 14, weight: .semibold))
                .frame(width: 23, height: 18)
        }
        .accessibilityLabel("Whentide options")
        .help("Whentide options")
    }
}
