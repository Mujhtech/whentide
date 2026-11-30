import SwiftUI

@main
struct WhentideApp: App {
    var body: some Scene {
        Window("Whentide", id: "clocks") {
            ContentView()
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
