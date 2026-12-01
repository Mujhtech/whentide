import SwiftUI

struct ClockBoard: View {
    let store: TideStore
    let date: Date
    let home: TimeZone
    let uses24Hours: Bool
    @Binding var workspaceID: String?
    let add: () -> Void
    let edit: (WorldClock) -> Void
    let remind: (WorldClock) -> Void
    let manageWorkspaces: () -> Void
    let chooseMenuBarLocation: () -> Void
    @AppStorage(MenuBarClock.preferenceKey) private var menuBarZoneID = MenuBarClock.local

    private var visible: [WorldClock] {
        store.clocks.filter { workspaceID == nil || $0.workspaceID == workspaceID }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Text("World clocks")
                    .font(.system(size: 25, weight: .medium, design: .serif))
                    .tracking(-0.8)
                    .lineLimit(1)
                Spacer(minLength: 4)
                MenuBarCityPicker(clocks: store.clocks, chooseAnother: chooseMenuBarLocation)
                    .tideGlassButton()
                    .controlSize(.small)
                    .buttonBorderShape(.capsule)
                Button("Add city", systemImage: "plus", action: add)
                    .tideGlassButton()
                    .controlSize(.small)
                    .buttonBorderShape(.capsule)
                    .help("Add a city (⌘N)")
                    .keyboardShortcut("n", modifiers: .command)
            }
            .padding(.horizontal, 19)
            .padding(.top, 17)

            HStack(spacing: 8) {
                Text("Workspace")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                Picker("Workspace", selection: $workspaceID) {
                    Label("All cities", systemImage: "globe").tag(String?.none)
                    ForEach(store.workspaces) { workspace in
                        Label(workspace.name, systemImage: workspace.symbol)
                            .tag(Optional(workspace.id))
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .controlSize(.small)
                .accessibilityLabel("Filter by workspace")
                .lineLimit(1)
                .frame(maxWidth: 164, alignment: .leading)
                Spacer(minLength: 4)
                Button("Manage…", systemImage: "folder.badge.gearshape", action: manageWorkspaces)
                    .tideGlassButton()
                    .controlSize(.small)
                    .buttonBorderShape(.capsule)
                    .fixedSize()
                    .accessibilityLabel("Manage workspaces")
                    .help("Create, rename, or remove workspaces")
            }
            .padding(.horizontal, 19)
            .frame(height: 29)
            .padding(.top, 8)
            .padding(.bottom, 7)

            Rectangle().fill(TideInk.rule).frame(height: 1).padding(.horizontal, 19)
            if visible.isEmpty {
                VStack(spacing: 9) {
                    Text(workspaceID == nil ? "No saved cities" : "No cities in this workspace yet")
                        .foregroundStyle(TideInk.secondary)
                    Button("Add a city", action: add)
                        .buttonStyle(.link).foregroundStyle(TideInk.teal)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(visible) { clock in
                            let workspace = store.workspaces.first { $0.id == clock.workspaceID }
                            let isMenuBarCity = menuBarZoneID == clock.zoneID
                            ClockRow(clock: clock, workspaceName: workspace?.name, isMenuBarCity: isMenuBarCity,
                                     date: date, home: home, uses24Hours: uses24Hours,
                                     edit: { edit(clock) }, remind: { remind(clock) },
                                     changeMenuBarCity: {
                                         menuBarZoneID = isMenuBarCity ? MenuBarClock.local : clock.zoneID
                                     })
                            if clock.id != visible.last?.id {
                                Rectangle().fill(TideInk.rule.opacity(0.8)).frame(height: 1)
                                    .padding(.leading, 76).padding(.trailing, 19)
                            }
                        }
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .onChange(of: store.workspaces, initial: true) {
            if let workspaceID, !store.workspaces.contains(where: { $0.id == workspaceID }) {
                self.workspaceID = nil
            }
        }
    }
}

private struct ClockRow: View {
    let clock: WorldClock
    let workspaceName: String?
    let isMenuBarCity: Bool
    let date: Date
    let home: TimeZone
    let uses24Hours: Bool
    let edit: () -> Void
    let remind: () -> Void
    let changeMenuBarCity: () -> Void
    @State private var hovering = false

    var body: some View {
        let reading = ClockReading(date: date, zone: clock.timeZone, uses24Hours: uses24Hours)
        let utc = ClockReading.utcOffset(clock.timeZone, at: date)
        Button(action: edit) {
            HStack(spacing: 12) {
                CityStamp(identifier: clock.zoneID)
                    .frame(width: 44, height: 44).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 5) {
                        Text(verbatim: clock.city)
                            .font(.system(size: 15, weight: .semibold))
                        if isMenuBarCity {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 9))
                                .foregroundStyle(TideInk.teal)
                                .accessibilityLabel("Shown in menu bar")
                        }
                    }
                    HStack(spacing: 4) {
                        Text(verbatim: utc)
                        if let workspaceName {
                            Text("·")
                            Text(verbatim: workspaceName)
                        }
                    }
                    .font(.system(size: 10))
                    .foregroundStyle(TideInk.secondary)
                }
                .lineLimit(1).truncationMode(.tail)
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 3) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(verbatim: reading.time)
                            .font(.system(size: 23, weight: .regular))
                            .monospacedDigit().tracking(-0.8)
                        if let period = reading.period {
                            Text(verbatim: period).font(.system(size: 9, weight: .medium, design: .monospaced))
                        }
                    }
                    Text(verbatim: relativeTime)
                        .font(.system(size: 10))
                        .foregroundStyle(TideInk.secondary)
                }
                .fixedSize(horizontal: true, vertical: false)
            }
            .padding(.horizontal, 19)
            .frame(height: 61)
            .background(hovering ? TideInk.tint.opacity(0.5) : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .contextMenu {
            Button("Edit clock…", systemImage: "pencil", action: edit)
            Button("Set reminder…", systemImage: "bell", action: remind)
            Divider()
            Button(isMenuBarCity ? "Use local time in menu bar" : "Show in menu bar",
                   systemImage: isMenuBarCity ? "pin.slash" : "pin", action: changeMenuBarCity)
        }
        .help("Edit " + clock.city)
    }

    private var relativeTime: String {
        let difference = ClockReading.difference(clock.timeZone, from: home, at: date)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let localDay = date.addingTimeInterval(TimeInterval(home.secondsFromGMT(for: date)))
        let remoteDay = date.addingTimeInterval(TimeInterval(clock.timeZone.secondsFromGMT(for: date)))
        let day = calendar.dateComponents([.day], from: calendar.startOfDay(for: localDay), to: calendar.startOfDay(for: remoteDay)).day ?? 0
        switch day {
        case -1: return "Yesterday · " + difference
        case 0: return difference
        case 1: return "Tomorrow · " + difference
        default:
            let signedDays = day > 0 ? "+\(day)" : "−\(abs(day))"
            return "\(signedDays) days · " + difference
        }
    }
}
