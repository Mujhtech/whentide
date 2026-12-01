import SwiftUI

struct CityPostcard: View {
    let zoneID: String
    @AppStorage("whentide.uses24Hours") private var uses24Hours = false

    var body: some View {
        let illustration = CityIllustration(identifier: zoneID)
        let zone = TimeZone(identifier: zoneID) ?? .gmt
        let ink = Color(red: 0.115, green: 0.225, blue: 0.218)
        TimelineView(.everyMinute) { tick in
            let reading = ClockReading(date: tick.date, zone: zone, uses24Hours: uses24Hours)
            ZStack(alignment: .leading) {
                illustration.paper
                illustration
                    .frame(width: 180, height: 180)
                    .mask(LinearGradient(stops: [
                        .init(color: .clear, location: 0),
                        .init(color: .black, location: 0.22)
                    ], startPoint: .leading, endPoint: .trailing))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    if let location = ZoneCatalog.location(for: zoneID) {
                        Text(verbatim: location.region.uppercased())
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .tracking(1.4)
                            .foregroundStyle(ink.opacity(0.8))
                            .lineLimit(1)
                    }
                    Text(verbatim: ZoneCatalog.city(for: zoneID))
                        .font(.system(size: 30, weight: .medium, design: .serif))
                        .tracking(-1.1)
                        .minimumScaleFactor(0.66).lineLimit(2)
                        .padding(.top, 4)
                    Spacer(minLength: 2)
                    Text(verbatim: [reading.time, reading.period].compactMap { $0 }.joined(separator: " "))
                        .font(.system(size: 21, weight: .medium))
                        .monospacedDigit()
                    Text(verbatim: ClockReading.difference(zone, from: .autoupdatingCurrent, at: tick.date)
                         + " · " + ClockReading.utcOffset(zone, at: tick.date))
                        .font(.system(size: 11))
                        .padding(.top, 3)
                }
                .foregroundStyle(ink)
                .padding(.leading, 17)
                .padding(.vertical, 17)
                .frame(maxWidth: 217, alignment: .leading)
            }
            .frame(height: 166)
            .clipShape(RoundedRectangle(cornerRadius: 13))
            .accessibilityElement(children: .combine)
        }
    }
}
