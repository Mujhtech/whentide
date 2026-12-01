import SwiftUI

struct ContentView: View {
    let store: TideStore
    var isMenuBar = false
    @State private var workspaceID: String?
    @State private var browsingReminders = false
    @State private var editor: Editor?
    @AppStorage("whentide.uses24Hours") private var uses24Hours = false
    @AppStorage(MenuBarClock.preferenceKey) private var menuBarZoneID = MenuBarClock.local

    static let width: CGFloat = 424
    static let height: CGFloat = 543
    static let bodyHeight: CGFloat = height - 48

    private enum Editor {
        case clock(WorldClock?)
        case reminder(TideReminder?, zoneID: String)
        case workspaces
        case menuBarLocation
    }

    var body: some View {
        if isMenuBar {
            VStack(spacing: 0) {
                ZStack(alignment: .trailing) {
                    wordmark.frame(maxWidth: .infinity)
                    options
                        .menuStyle(.borderlessButton)
                        .menuIndicator(.hidden)
                        .fixedSize()
                        .modifier(PanelMenuGlass())
                }
                .padding(.horizontal, 17)
                .frame(height: 48)
                page.frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: Self.width, height: Self.height)
            .background(TideInk.surface.opacity(0.45))
            .background(.regularMaterial)
            .foregroundStyle(TideInk.text)
        } else {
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
    }

    @ViewBuilder private var page: some View {
        if let editor {
            switch editor {
            case .clock(let clock):
                ClockEditor(store: store, clock: clock, initialWorkspaceID: workspaceID, onClose: closeEditor)
            case .reminder(let reminder, let zoneID):
                ReminderEditor(store: store, reminder: reminder, initialZoneID: zoneID, onClose: closeEditor)
            case .workspaces:
                WorkspaceManager(store: store, selectedWorkspaceID: workspaceID,
                                 select: selectWorkspace, onClose: closeEditor)
            case .menuBarLocation:
                MenuBarLocationEditor(initialZoneID: menuBarZoneID, preferredIDs: store.clocks.map(\.zoneID),
                                      onCancel: closeEditor) { id in
                    menuBarZoneID = id
                    closeEditor()
                }
            }
        } else {
            TimelineView(.everyMinute) { timeline in
                if browsingReminders {
                    ReminderBoard(reminders: store.reminders, uses24Hours: uses24Hours, now: timeline.date,
                                  back: { browsingReminders = false }, add: { newReminder() },
                                  edit: { editor = .reminder($0, zoneID: $0.zoneID) })
                } else {
                    VStack(spacing: 0) {
                        LocalTimeCard(date: timeline.date, zone: .autoupdatingCurrent, uses24Hours: uses24Hours)
                            .padding(.horizontal, 17)
                        ClockBoard(store: store, date: timeline.date, home: .autoupdatingCurrent,
                                   uses24Hours: uses24Hours, workspaceID: $workspaceID,
                                   add: { editor = .clock(nil) }, edit: { editor = .clock($0) },
                                   remind: { newReminder(zoneID: $0.zoneID) },
                                   manageWorkspaces: { editor = .workspaces },
                                   chooseMenuBarLocation: { editor = .menuBarLocation })
                        ReminderTray(next: store.reminders.first { $0.date > timeline.date }, uses24Hours: uses24Hours,
                                     browse: { browsingReminders = true }, add: { newReminder() })
                    }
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
                Button(browsingReminders ? "World clocks" : "Reminders",
                       systemImage: browsingReminders ? "globe" : "bell") { browsingReminders.toggle() }
                Divider()
            }
            Toggle("24-hour time", isOn: $uses24Hours)
            MenuBarCityPicker(clocks: store.clocks,
                              chooseAnother: editor == nil ? { editor = .menuBarLocation } : nil)
            DockOptions(isMenuBar: isMenuBar)
            Divider()
            AboutWhentideButton()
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

    private func newReminder(zoneID: String = TimeZone.autoupdatingCurrent.identifier) {
        editor = .reminder(nil, zoneID: zoneID)
    }

    private func selectWorkspace(_ id: String?) {
        workspaceID = id
        browsingReminders = false
    }
}

private struct PanelMenuGlass: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content.padding(5).glassEffect(.regular.interactive(), in: .capsule)
        } else {
            content.padding(5).background(.regularMaterial, in: Capsule())
        }
    }
}
