import AppKit
import Combine
import SwiftUI

enum MenuBarClock {
    static let preferenceKey = "whentide.menuBarZoneID"
    static let local = ""

    static func resolve(_ selection: String) -> String {
        TimeZone(identifier: selection) != nil ? selection : local
    }

    static func title(selection: String, date: Date, uses24Hours: Bool) -> String {
        let zone = TimeZone(identifier: selection) ?? .autoupdatingCurrent
        let reading = ClockReading(date: date, zone: zone, uses24Hours: uses24Hours)
        let time = [reading.time, reading.period].compactMap { $0 }.joined(separator: " ")
        return ZoneCatalog.city(for: zone.identifier) + " " + time
    }
}

struct MenuBarCityPicker: View {
    let clocks: [WorldClock]
    let chooseAnother: (() -> Void)?
    @AppStorage(MenuBarClock.preferenceKey) private var selection = MenuBarClock.local

    var body: some View {
        Menu("Menu bar clock", systemImage: "menubar.rectangle") {
            Picker("Menu bar clock", selection: $selection) {
                Text("Local time · " + ZoneCatalog.city(for: TimeZone.autoupdatingCurrent.identifier))
                    .tag(MenuBarClock.local)
                ForEach(zoneIDs, id: \.self) { id in
                    Text(verbatim: ZoneCatalog.city(for: id)).tag(id)
                }
            }
            .labelsHidden()
            .pickerStyle(.inline)
            if let chooseAnother {
                Divider()
                Button("Choose another city…", systemImage: "magnifyingglass", action: chooseAnother)
            }
        }
        .accessibilityLabel("Menu bar clock")
        .accessibilityValue(ZoneCatalog.city(for: selection == MenuBarClock.local
                                            ? TimeZone.autoupdatingCurrent.identifier : selection))
        .help("Choose the location shown in the menu bar")
    }

    private var zoneIDs: [String] {
        var ids = Set(clocks.map(\.zoneID))
        if selection != MenuBarClock.local { ids.insert(selection) }
        return ids.sorted {
            ZoneCatalog.city(for: $0).localizedStandardCompare(ZoneCatalog.city(for: $1)) == .orderedAscending
        }
    }
}

/// Keeps the status item on the current minute even when every app window is closed.
@MainActor
final class MenuBarMinuteClock: NSObject, ObservableObject {
    @Published private(set) var date = Date.now
    private var timer: Timer?

    override init() {
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(reschedule),
                                               name: .NSSystemClockDidChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reschedule),
                                               name: .NSSystemTimeZoneDidChange, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(reschedule),
                                                           name: NSWorkspace.didWakeNotification, object: nil)
        reschedule()
    }

    @objc private func reschedule() {
        timer?.invalidate()
        date = .now
        let nextMinute = Date(timeIntervalSince1970: (floor(date.timeIntervalSince1970 / 60) + 1) * 60)
        let timer = Timer(fireAt: nextMinute, interval: 60, target: self,
                          selector: #selector(tick), userInfo: nil, repeats: true)
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    @objc private func tick() { date = .now }
}
