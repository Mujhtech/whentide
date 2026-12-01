import AppKit
import SwiftUI

enum DockPresence {
    static let preferenceKey = "whentide.showInDock"
    static let windowID = "clocks"

    @discardableResult
    static func apply(showsInDock: Bool) -> Bool {
        let policy: NSApplication.ActivationPolicy = showsInDock ? .regular : .accessory
        return NSApp.activationPolicy() == policy || NSApp.setActivationPolicy(policy)
    }
}

struct DockOptions: View {
    let isMenuBar: Bool
    @AppStorage(DockPresence.preferenceKey) private var showsInDock = false
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Toggle("Show in Dock", isOn: Binding(
            get: { showsInDock },
            set: { enabled in
                guard DockPresence.apply(showsInDock: enabled) else { return }
                showsInDock = enabled
            }
        ))
        if isMenuBar {
            Button("Open Main Window", systemImage: "macwindow") {
                openWindow(id: DockPresence.windowID)
                NSApp.activate()
            }
        }
    }
}
