import SwiftUI

struct LocalTimeCard: View {
    let date: Date
    let zone: TimeZone
    let uses24Hours: Bool

    var body: some View {
        let reading = ClockReading(date: date, zone: zone, uses24Hours: uses24Hours)
        let city = ZoneCatalog.city(for: zone.identifier)
        ZStack(alignment: .leading) {
            CoastArtwork(daylight: ClockReading.daylight(in: zone, at: date))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    Circle().fill(Color(red: 0.83, green: 0.86, blue: 0.56)).frame(width: 5, height: 5)
                    Text("LOCAL TIME").tracking(1.65)
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    Rectangle().fill(TideInk.cream.opacity(0.36)).frame(width: 1, height: 8)
                    Text(verbatim: date.formatted(.dateTime.month(.abbreviated).day()).uppercased())
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .tracking(0.7)
                }
                .foregroundStyle(TideInk.cream.opacity(0.86))
                Spacer(minLength: 4)
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(verbatim: reading.time)
                        .font(.system(size: 53, weight: .regular, design: .serif))
                        .tracking(-2.5).monospacedDigit()
                    if let period = reading.period {
                        Text(verbatim: period)
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                    }
                }
                .foregroundStyle(TideInk.cream)
                Spacer(minLength: 4)
                HStack(spacing: 5) {
                    Image(systemName: "location.north.fill")
                        .font(.system(size: 9, weight: .medium))
                    Text(verbatim: city).font(.system(size: 13, weight: .semibold)).lineLimit(1)
                    Text("·").opacity(0.58)
                    Text(verbatim: ClockReading.utcOffset(zone, at: date))
                        .font(.system(size: 10, design: .monospaced)).opacity(0.85)
                }
                .foregroundStyle(TideInk.cream)
            }
            .padding(.vertical, 17)
            .padding(.leading, 19)
            .frame(maxWidth: 215, alignment: .leading)
        }
        .frame(height: 140)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
