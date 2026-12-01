import Foundation
import Observation

@MainActor @Observable
final class TideStore {
    let workspaces = ClockWorkspace.starters
    private(set) var clocks: [WorldClock]

    private struct Snapshot: Codable {
        var clocks: [WorldClock]
        var reminders: [String] = []
    }

    private static let storageKey = "Whentide.library.v1"
    private let defaults: UserDefaults

    init(
        defaults: UserDefaults = .standard,
        localZone: TimeZone = .autoupdatingCurrent
    ) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.storageKey),
           let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) {
            clocks = snapshot.clocks
        } else {
            clocks = [
                WorldClock(zoneID: localZone.identifier == "America/New_York" ? "America/Los_Angeles" : "America/New_York", workspaceID: "Work"),
                WorldClock(zoneID: localZone.identifier == "Europe/London" ? "Europe/Paris" : "Europe/London", workspaceID: "Work"),
                WorldClock(zoneID: localZone.identifier == "Asia/Tokyo" ? "Asia/Singapore" : "Asia/Tokyo", workspaceID: "Personal")
            ]
            persist()
        }
    }

    func addClock(zoneID: String, workspaceID: String?) throws {
        try validateClock(zoneID: zoneID, workspaceID: workspaceID)
        clocks.append(WorldClock(zoneID: zoneID, workspaceID: workspaceID))
        persist()
    }

    func updateClock(_ clock: WorldClock, zoneID: String, workspaceID: String?) throws {
        guard let index = clocks.firstIndex(where: { $0.id == clock.id }) else { throw TideError.clockRemoved }
        if clocks[index].zoneID == zoneID, clocks[index].workspaceID == workspaceID { return }
        try validateClock(zoneID: zoneID, workspaceID: workspaceID, excluding: clock.id)
        clocks[index].zoneID = zoneID
        clocks[index].workspaceID = workspaceID
        persist()
    }

    func removeClock(_ clock: WorldClock) {
        clocks.removeAll { $0.id == clock.id }
        persist()
    }

    private func validateClock(zoneID: String, workspaceID: String?, excluding id: UUID? = nil) throws {
        if let workspaceID, !workspaces.contains(where: { $0.id == workspaceID }) {
            throw TideError.missingWorkspace
        }
        guard TimeZone(identifier: zoneID) != nil else { throw TideError.unknownZone }
        if clocks.contains(where: { $0.id != id && $0.zoneID == zoneID && $0.workspaceID == workspaceID }) {
            throw TideError.duplicateClock
        }
    }

    private func persist() {
        let snapshot = Snapshot(clocks: clocks)
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: Self.storageKey)
        }
    }
}
