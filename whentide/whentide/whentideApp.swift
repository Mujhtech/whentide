import AppKit
import OSLog
import SwiftUI
import WidgetKit

@main
struct WhentideApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @State private var store = TideStore()
    @StateObject private var clock = MenuBarMinuteClock()
    @AppStorage(DockPresence.preferenceKey) private var showsInDock = false
    @AppStorage(MenuBarClock.preferenceKey) private var menuBarZoneID = MenuBarClock.local
    @AppStorage("whentide.uses24Hours") private var uses24Hours = false

    var body: some Scene {
        let selection = MenuBarClock.resolve(menuBarZoneID)
        let title = MenuBarClock.title(selection: selection, date: clock.date, uses24Hours: uses24Hours)
        Window("Whentide", id: DockPresence.windowID) {
            ContentView(store: store)
        }
        .defaultLaunchBehavior(showsInDock ? .presented : .suppressed)
        .restorationBehavior(.disabled)
        .defaultPosition(.center)
        .defaultSize(width: ContentView.width, height: ContentView.bodyHeight)
        .windowResizability(.contentSize)
        .windowToolbarStyle(.unifiedCompact(showsTitle: false))
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(replacing: .appInfo) { AboutWhentideButton() }
        }

        MenuBarExtra {
            ContentView(store: store, isMenuBar: true)
        } label: {
            Label(title, systemImage: "water.waves")
                .labelStyle(.titleAndIcon)
        }
        .menuBarExtraStyle(.window)
        .onChange(of: menuBarZoneID, initial: true) {
            if menuBarZoneID != selection { menuBarZoneID = selection }
        }
        .onChange(of: Set(store.clocks.map(\.zoneID))) { previous, current in
            if previous.contains(menuBarZoneID), !current.contains(menuBarZoneID) {
                menuBarZoneID = MenuBarClock.local
            }
        }
        .onChange(of: widgetSnapshot, initial: true) { _, snapshot in
            do {
                if try snapshot.saveIfChanged() {
                    WidgetCenter.shared.reloadTimelines(ofKind: WidgetClockSnapshot.kind)
                }
            } catch {
                Logger(subsystem: "mujhtech.whentide", category: "Widgets")
                    .error("Could not publish world clocks: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    private var widgetSnapshot: WidgetClockSnapshot {
        WidgetClockSnapshot(menuBarZoneID: menuBarZoneID, savedZoneIDs: store.clocks.map(\.zoneID),
                            uses24Hours: uses24Hours)
    }
}

private final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        DockPresence.apply(showsInDock: UserDefaults.standard.bool(forKey: DockPresence.preferenceKey))
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
}
