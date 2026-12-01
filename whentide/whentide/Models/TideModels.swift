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

enum TideError: LocalizedError {
    case unknownZone, duplicateClock, clockRemoved
    case missingWorkspace, blankWorkspaceName, duplicateWorkspaceName

    var errorDescription: String? {
        switch self {
        case .unknownZone: "Choose an available time zone."
        case .duplicateClock: "This city is already saved here."
        case .clockRemoved: "This clock has already been removed."
        case .missingWorkspace: "This workspace was removed. Choose another workspace."
        case .blankWorkspaceName: "Give this workspace a name."
        case .duplicateWorkspaceName: "A workspace with that name already exists."
        }
    }
}
