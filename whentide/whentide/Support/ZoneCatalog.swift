import Foundation

struct ZoneLocation: Identifiable, Hashable {
    let id: String
    let city: String
    let region: String

    var timeZone: TimeZone { TimeZone(identifier: id) ?? .gmt }
}

enum ZoneCatalog {
    // macOS ships the IANA table with its time zone database. It pairs each
    // civil time zone with a country, including cities that share an offset.
    private static let locations: [ZoneLocation] = {
        let table = try? String(contentsOfFile: "/usr/share/zoneinfo/zone.tab", encoding: .utf8)
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.dateFormat = "VVV"
        let referenceDate = Date()

        func location(id: String, country: String?) -> ZoneLocation? {
            guard let zone = TimeZone(identifier: id) else { return nil }
            formatter.timeZone = zone
            let region = country.flatMap { Locale.current.localizedString(forRegionCode: $0) }
                ?? String(id.split(separator: "/").first ?? "")
            return ZoneLocation(id: id, city: formatter.string(from: referenceDate), region: region)
        }

        var result: [ZoneLocation] = table?.split(separator: "\n").compactMap { row in
            guard !row.hasPrefix("#") else { return nil }
            let columns = row.split(separator: "\t")
            guard columns.count >= 3 else { return nil }
            return location(id: String(columns[2]), country: String(columns[0]))
        } ?? []
        if result.isEmpty {
            result = TimeZone.knownTimeZoneIdentifiers.filter { $0.contains("/") }.compactMap {
                location(id: $0, country: nil)
            }
        }
        result.append(ZoneLocation(id: "UTC", city: "UTC", region: "Coordinated Universal Time"))
        return result.sorted { $0.city.localizedStandardCompare($1.city) == .orderedAscending }
    }()

    private static let byID = Dictionary(uniqueKeysWithValues: locations.map { ($0.id, $0) })
    private static let suggested = [
        "America/New_York", "Europe/London", "Asia/Tokyo", "Africa/Lagos",
        "America/Los_Angeles", "Europe/Paris", "Asia/Kolkata", "Australia/Sydney"
    ]

    static func location(for zoneID: String) -> ZoneLocation? { byID[zoneID] }

    static func city(for zoneID: String) -> String {
        if let city = byID[zoneID]?.city { return city }
        if ["GMT", "Etc/UTC", "Etc/GMT"].contains(zoneID) { return "UTC" }
        let component = zoneID.split(separator: "/").last.map(String.init) ?? zoneID
        return component.replacingOccurrences(of: "_", with: " ")
    }

    static func search(_ query: String) -> [ZoneLocation] {
        let words = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !words.isEmpty else {
            return suggested.compactMap { byID[$0] } + locations.filter { !suggested.contains($0.id) }
        }
        return locations.filter {
            $0.city.localizedStandardContains(words)
                || $0.region.localizedStandardContains(words)
                || $0.id.localizedStandardContains(words)
        }
    }
}
