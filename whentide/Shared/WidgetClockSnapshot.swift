import Foundation

/// The app publishes only the clock settings that appear in a widget.
nonisolated struct WidgetClockSnapshot: Codable, Equatable, Sendable {
    static let kind = "WhentideWorldClocks"
    static let appGroup = "6JR3ZGLPD6.mujhtech.whentide.widgets"

    let menuBarZoneID: String
    let savedZoneIDs: [String]
    let uses24Hours: Bool

    init(menuBarZoneID: String = "", savedZoneIDs: [String] = [], uses24Hours: Bool = false) {
        self.menuBarZoneID = TimeZone(identifier: menuBarZoneID) == nil ? "" : menuBarZoneID
        var displayedZones: [String] = []
        for zoneID in savedZoneIDs where !displayedZones.contains(zoneID) && TimeZone(identifier: zoneID) != nil {
            displayedZones.append(zoneID)
            if displayedZones.count == 3 { break }
        }
        self.savedZoneIDs = displayedZones
        self.uses24Hours = uses24Hours
    }

    private static var fileURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)?
            .appendingPathComponent("world-clocks.json")
    }

    static func load() -> Self? {
        fileURL.flatMap(read(from:))
    }

    /// Atomic replacement lets WidgetKit read the previous snapshot during an update.
    func saveIfChanged() throws -> Bool {
        guard let url = Self.fileURL else { throw CocoaError(.fileWriteNoPermission) }
        guard Self.read(from: url) != self else { return false }
        try JSONEncoder().encode(self).write(to: url, options: .atomic)
        return true
    }

    private static func read(from url: URL) -> Self? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Self.self, from: data)
    }
}
