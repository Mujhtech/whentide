import Foundation

struct ClockReading {
    let time: String
    let period: String?

    init(date: Date, zone: TimeZone, uses24Hours: Bool) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let hour = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        time = String(format: uses24Hours ? "%02d:%02d" : "%d:%02d",
                      uses24Hours ? hour : (hour + 11) % 12 + 1, minute)
        period = uses24Hours ? nil : (hour < 12 ? "AM" : "PM")
    }

    static func offset(_ seconds: Int) -> String {
        let minutes = abs(seconds) / 60
        return String(minutes / 60) + (minutes % 60 == 0 ? "" : String(format: ":%02d", minutes % 60))
    }

    static func utcOffset(_ zone: TimeZone, at date: Date) -> String {
        let seconds = zone.secondsFromGMT(for: date)
        return seconds == 0 ? "UTC" : "UTC" + (seconds > 0 ? "+" : "−") + offset(seconds)
    }

    static func difference(_ zone: TimeZone, from home: TimeZone, at date: Date) -> String {
        let delta = zone.secondsFromGMT(for: date) - home.secondsFromGMT(for: date)
        guard delta != 0 else { return "Same time" }
        let minutes = abs(delta) / 60
        let hoursText = minutes >= 60 ? "\(minutes / 60)h" : ""
        let minuteText = minutes % 60 == 0 ? "" : "\(minutes % 60)m"
        return hoursText + minuteText + (delta > 0 ? " ahead" : " behind")
    }

    static func daylight(in zone: TimeZone, at date: Date) -> Bool {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return (6..<18).contains(calendar.component(.hour, from: date))
    }
}
