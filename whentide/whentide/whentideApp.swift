import SwiftUI

@main
struct WhentideApp: App {
    @State private var store = TideStore()

    var body: some Scene {
        Window("Whentide", id: "clocks") {
            ContentView(store: store)
        }
        .defaultLaunchBehavior(.presented)
        .restorationBehavior(.disabled)
        .defaultPosition(.center)
        .defaultSize(width: ContentView.width, height: ContentView.bodyHeight)
        .windowResizability(.contentSize)
        .windowToolbarStyle(.unifiedCompact(showsTitle: false))
        .commands { CommandGroup(replacing: .newItem) {} }
    }
}
