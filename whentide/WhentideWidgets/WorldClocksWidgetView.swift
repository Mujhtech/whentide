import SwiftUI
import WidgetKit

struct WorldClocksWidgetView: View {
    let entry: WorldClocksEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        WorldClocksWidgetContent(entry: entry, family: family)
            .containerBackground(for: .widget) {
                WorldClocksWidgetContent.backgroundColor(for: family, colorScheme: colorScheme)
            }
    }
}

struct WorldClocksWidgetContent: View {
    let entry: WorldClocksEntry
    let family: WidgetFamily

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.showsWidgetContainerBackground) private var showsBackground
    @Environment(\.locale) private var locale

    private var featuredZone: TimeZone {
        TimeZone(identifier: entry.snapshot.menuBarZoneID) ?? .autoupdatingCurrent
    }

    static func backgroundColor(for family: WidgetFamily, colorScheme: ColorScheme) -> Color {
        if family == .systemSmall { return Color(red: 0.08, green: 0.21, blue: 0.21) }
        return colorScheme == .dark ? Color(red: 0.13, green: 0.18, blue: 0.17) : Color(red: 0.97, green: 0.96, blue: 0.92)
    }

    private var ink: Color {
        guard renderingMode == .fullColor, showsBackground else { return .primary }
        return family == .systemSmall || colorScheme == .dark
            ? Color(red: 0.99, green: 0.96, blue: 0.85) : Color(red: 0.12, green: 0.23, blue: 0.20)
    }

    var body: some View {
        Group {
            if family == .systemSmall { featuredClock } else { clockList }
        }
        .foregroundStyle(ink)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var featuredClock: some View {
        let zone = featuredZone
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 6) {
                CityStamp(identifier: zone.identifier).frame(width: 49, height: 49)
                Spacer(minLength: 0)
                Text(.currentDate, format: Date.FormatStyle(locale: locale, timeZone: zone).month(.abbreviated).day())
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .multilineTextAlignment(.trailing)
                    .lineLimit(1)
                    .foregroundStyle(ink.opacity(0.83))
            }
            Spacer(minLength: 5)
            Text(verbatim: ZoneCatalog.city(for: zone.identifier))
                .font(.system(size: 19, weight: .medium, design: .serif))
                .lineLimit(1).minimumScaleFactor(0.65)
            time(in: zone)
                .font(.system(size: 33, weight: .medium, design: .rounded))
                .tracking(-1.4)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(15)
        .environment(\.timeZone, zone)
        .accessibilityElement(children: .combine)
    }

    private var clockList: some View {
        let savedZones = entry.snapshot.savedZoneIDs.compactMap(TimeZone.init(identifier:))
        let zones = savedZones.isEmpty ? [featuredZone] : savedZones
        return VStack(alignment: .leading, spacing: 0) {
            Text("World clocks")
                .font(.system(size: 19, weight: .medium, design: .serif))
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 4)
            ForEach(zones, id: \.identifier) { zone in
                HStack(spacing: 8) {
                    CityStamp(identifier: zone.identifier).frame(width: 29, height: 29)
                    Text(verbatim: ZoneCatalog.city(for: zone.identifier))
                        .font(.system(size: 14, weight: .medium))
                        .lineLimit(1).minimumScaleFactor(0.75)
                    Spacer(minLength: 2)
                    time(in: zone)
                        .font(.system(size: 17, weight: .medium))
                        .multilineTextAlignment(.trailing)
                        .frame(width: 94, alignment: .trailing)
                }
                .frame(maxHeight: 40)
                .accessibilityElement(children: .combine)
                if zone.identifier != zones.last?.identifier {
                    Rectangle().fill(ink.opacity(0.15)).frame(height: 0.5).padding(.leading, 37)
                }
            }
            if savedZones.isEmpty {
                Text("Add cities in Whentide to see them here.")
                    .font(.caption)
                    .foregroundStyle(ink.opacity(0.8))
                    .padding(.top, 6)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
    }

    private func time(in zone: TimeZone) -> some View {
        var components = Locale.Components(locale: locale)
        components.hourCycle = entry.snapshot.uses24Hours ? .zeroToTwentyThree : .oneToTwelve
        let clockLocale = Locale(components: components)
        let style = Date.FormatStyle(locale: clockLocale, timeZone: zone)
            .hour(entry.snapshot.uses24Hours ? .twoDigits(amPM: .omitted) : .defaultDigits(amPM: .abbreviated))
            .minute(.twoDigits)
        return Text(.currentDate, format: style)
            .environment(\.locale, clockLocale)
            .environment(\.timeZone, zone)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }
}
