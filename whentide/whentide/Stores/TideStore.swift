import Foundation
import Observation

@MainActor @Observable
final class TideStore {
    private(set) var workspaces: [ClockWorkspace]
    private(set) var clocks: [WorldClock]
    private(set) var reminders: [TideReminder]

    private struct Snapshot: Codable {
        // Nil identifies the original Work/Personal format. An empty array is
        // valid when the user has removed every workspace.
        var workspaces: [ClockWorkspace]?
        var clocks: [WorldClock]
        var reminders: [TideReminder]
    }

    private static let storageKey = "Whentide.library.v1"
    private let defaults: UserDefaults
    private let notifications: any ReminderScheduling
    @ObservationIgnored private var savingReminderIDs: Set<UUID> = []

    init(
        defaults: UserDefaults = .standard,
        notifications: (any ReminderScheduling)? = nil,
        localZone: TimeZone = .autoupdatingCurrent
    ) {
        self.defaults = defaults
        self.notifications = notifications ?? ReminderNotifications.shared
        if let data = defaults.data(forKey: Self.storageKey),
           let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) {
            workspaces = snapshot.workspaces ?? ClockWorkspace.starters
            clocks = snapshot.clocks
            reminders = snapshot.reminders.sorted { $0.date < $1.date }
            if snapshot.workspaces == nil { persist() }
        } else {
            workspaces = ClockWorkspace.starters
            clocks = [
                WorldClock(zoneID: localZone.identifier == "America/New_York" ? "America/Los_Angeles" : "America/New_York", workspaceID: "Work"),
                WorldClock(zoneID: localZone.identifier == "Europe/London" ? "Europe/Paris" : "Europe/London", workspaceID: "Work"),
                WorldClock(zoneID: localZone.identifier == "Asia/Tokyo" ? "Asia/Singapore" : "Asia/Tokyo", workspaceID: "Personal")
            ]
            reminders = []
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

    @discardableResult
    func addWorkspace(named name: String) throws -> ClockWorkspace {
        let workspace = ClockWorkspace(id: UUID().uuidString, name: try validatedWorkspaceName(name))
        workspaces.append(workspace)
        persist()
        return workspace
    }

    func renameWorkspace(_ id: String, to name: String) throws {
        guard let index = workspaces.firstIndex(where: { $0.id == id }) else {
            throw TideError.missingWorkspace
        }
        workspaces[index].name = try validatedWorkspaceName(name, excluding: id)
        persist()
    }

    func removeWorkspace(_ id: String) {
        workspaces.removeAll { $0.id == id }
        for index in clocks.indices where clocks[index].workspaceID == id {
            clocks[index].workspaceID = nil
        }
        persist()
    }

    private func validatedWorkspaceName(_ name: String, excluding id: String? = nil) throws -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw TideError.blankWorkspaceName }
        if workspaces.contains(where: { $0.id != id && $0.name.localizedCaseInsensitiveCompare(trimmed) == .orderedSame }) {
            throw TideError.duplicateWorkspaceName
        }
        return trimmed
    }

    func saveReminder(id: UUID? = nil, title: String, date: Date, zoneID: String) async throws {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { throw TideError.emptyTitle }
        guard date > Date() else { throw TideError.pastReminder }
        guard TimeZone(identifier: zoneID) != nil else { throw TideError.unknownZone }
        if let id, !reminders.contains(where: { $0.id == id }) { throw TideError.reminderRemoved }

        let reminder = TideReminder(id: id ?? UUID(), title: title, zoneID: zoneID, date: date)
        guard savingReminderIDs.insert(reminder.id).inserted else { throw TideError.saveInProgress }
        defer { savingReminderIDs.remove(reminder.id) }
        try await notifications.schedule(reminder)
        if let id {
            // An editor in a second window may have removed the original while
            // macOS was confirming permission or scheduling its replacement.
            guard let index = reminders.firstIndex(where: { $0.id == id }) else {
                notifications.remove(id: id)
                throw TideError.reminderRemoved
            }
            reminders[index] = reminder
        } else {
            reminders.append(reminder)
        }
        reminders.sort { $0.date < $1.date }
        persist()
    }

    func removeReminder(_ reminder: TideReminder) {
        notifications.remove(id: reminder.id)
        reminders.removeAll { $0.id == reminder.id }
        persist()
    }

    private func persist() {
        let snapshot = Snapshot(workspaces: workspaces, clocks: clocks, reminders: reminders)
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: Self.storageKey)
        }
    }
}
