import AppKit
import SwiftUI

@main
struct WhentideApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @State private var store = TideStore()
    @AppStorage(DockPresence.preferenceKey) private var showsInDock = false

    var body: some Scene {
        Window("Whentide", id: DockPresence.windowID) {
            ContentView(store: store)
        }
        .defaultLaunchBehavior(showsInDock ? .presented : .suppressed)
        .restorationBehavior(.disabled)
        .defaultPosition(.center)
        .defaultSize(width: ContentView.width, height: ContentView.bodyHeight)
        .windowResizability(.contentSize)
        .windowToolbarStyle(.unifiedCompact(showsTitle: false))
        .commands { CommandGroup(replacing: .newItem) {} }

        MenuBarExtra("Whentide", systemImage: "water.waves") {
            ContentView(store: store, isMenuBar: true)
        }
        .menuBarExtraStyle(.window)
    }
}

private final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        DockPresence.apply(showsInDock: UserDefaults.standard.bool(forKey: DockPresence.preferenceKey))
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
}
