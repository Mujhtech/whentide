import Foundation

struct ClockWorkspace: Codable, Identifiable, Hashable {
    let id: String
    var name: String

    // Initial IDs also match the group strings already stored with older clocks.
    static let starters = [
        Self(id: "Work", name: "Work"),
        Self(id: "Personal", name: "Personal")
    ]

    var symbol: String {
        switch id {
        case "Work": "briefcase"
        case "Personal": "person"
        default: "folder"
        }
    }
}

struct WorldClock: Identifiable, Codable, Hashable {
    var id = UUID()
    var zoneID: String
    var workspaceID: String?

    private enum CodingKeys: String, CodingKey {
        case id, zoneID
        case workspaceID = "group"
    }

    var city: String { ZoneCatalog.city(for: zoneID) }
    var timeZone: TimeZone { TimeZone(identifier: zoneID) ?? .gmt }
}

struct TideReminder: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var zoneID: String
    var date: Date

    var city: String { ZoneCatalog.city(for: zoneID) }
    var timeZone: TimeZone { TimeZone(identifier: zoneID) ?? .gmt }
}

enum TideError: LocalizedError {
    case unknownZone, duplicateClock, clockRemoved, reminderRemoved
    case emptyTitle, pastReminder, notificationsDenied, saveInProgress
    case missingWorkspace, blankWorkspaceName, duplicateWorkspaceName

    var errorDescription: String? {
        switch self {
        case .unknownZone: "Choose an available time zone."
        case .duplicateClock: "This city is already saved here."
        case .clockRemoved: "This clock has already been removed."
        case .reminderRemoved: "This reminder has already been removed."
        case .emptyTitle: "Give your reminder a name."
        case .pastReminder: "Choose a time in the future."
        case .notificationsDenied: "Allow notifications for Whentide in System Settings to save this reminder."
        case .saveInProgress: "This reminder is already being saved."
        case .missingWorkspace: "This workspace was removed. Choose another workspace."
        case .blankWorkspaceName: "Give this workspace a name."
        case .duplicateWorkspaceName: "A workspace with that name already exists."
        }
    }
}
