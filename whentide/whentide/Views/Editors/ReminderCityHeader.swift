import SwiftUI

/// The selected city owns the wall clock used by the date and time fields below it.
struct ReminderCityHeader: View {
    let zoneID: String
    let date: Date
    let changeCity: () -> Void

    var body: some View {
        let art = CityIllustration(identifier: zoneID)
        let zone = TimeZone(identifier: zoneID) ?? .gmt
        let city = ZoneCatalog.city(for: zoneID)
        let ink = Color(red: 0.12, green: 0.22, blue: 0.21)
        Button(action: changeCity) {
            ZStack(alignment: .leading) {
                art.paper
                art
                    .frame(width: 115, height: 115)
                    .mask(LinearGradient(stops: [
                        .init(color: .clear, location: 0),
                        .init(color: .black, location: 0.28)
                    ], startPoint: .leading, endPoint: .trailing))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                VStack(alignment: .leading, spacing: 4) {
                    Text("TIME ZONE")
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .tracking(1.4)
                    HStack(alignment: .center, spacing: 6) {
                        Text(verbatim: city)
                            .font(.system(size: 25, weight: .medium, design: .serif))
                            .tracking(-0.8)
                            .lineLimit(1).minimumScaleFactor(0.7)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    Text(verbatim: [zone.localizedName(for: .generic, locale: .current), ClockReading.utcOffset(zone, at: date)]
                        .compactMap { $0 }.joined(separator: " · "))
                        .font(.system(size: 11)).lineLimit(1)
                }
                .foregroundStyle(ink)
                .frame(maxWidth: 228, alignment: .leading)
                .padding(.leading, 15)
            }
            .frame(height: 96)
            .clipped()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Change city")
        .accessibilityValue(city)
        .help("Choose the time zone for this reminder")
    }
}
