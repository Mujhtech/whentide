import SwiftUI

struct ContentView: View {
    let store: TideStore
    @State private var workspaceID: String?
    @State private var editor: Editor?
    @AppStorage("whentide.uses24Hours") private var uses24Hours = false

    static let width: CGFloat = 424
    static let height: CGFloat = 543
    static let bodyHeight: CGFloat = height - 48

    private enum Editor {
        case clock(WorldClock?)
        case workspaces
    }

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

    @ViewBuilder private var page: some View {
        if let editor {
            switch editor {
            case .clock(let clock):
                ClockEditor(store: store, clock: clock, initialWorkspaceID: workspaceID, onClose: closeEditor)
            case .workspaces:
                WorkspaceManager(store: store, selectedWorkspaceID: workspaceID,
                                 select: selectWorkspace, onClose: closeEditor)
            }
        } else {
            TimelineView(.everyMinute) { timeline in
                VStack(spacing: 0) {
                    LocalTimeCard(date: timeline.date, zone: .autoupdatingCurrent, uses24Hours: uses24Hours)
                        .padding(.horizontal, 17)
                    ClockBoard(store: store, date: timeline.date, home: .autoupdatingCurrent,
                               uses24Hours: uses24Hours, workspaceID: $workspaceID,
                               add: { editor = .clock(nil) }, edit: { editor = .clock($0) },
                               manageWorkspaces: { editor = .workspaces })
                }
            }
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
            if editor == nil {
                Button("Manage workspaces…", systemImage: "square.grid.2x2") { editor = .workspaces }
                Divider()
            }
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

    private func closeEditor() {
        if let workspaceID, !store.workspaces.contains(where: { $0.id == workspaceID }) {
            self.workspaceID = nil
        }
        editor = nil
    }

    private func selectWorkspace(_ id: String?) {
        workspaceID = id
    }
}
