import SwiftUI

struct ZoneSearchList: View {
    @Binding var selection: String?
    let preferredIDs: [String]
    @State private var query = ""
    @FocusState private var searchFocused: Bool
    @AppStorage("whentide.uses24Hours") private var uses24Hours = false

    private var matches: [ZoneLocation] {
        let results = ZoneCatalog.search(query)
        guard query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return results }
        let preferred = preferredIDs.compactMap { ZoneCatalog.location(for: $0) }
        let preferredSet = Set(preferred.map(\.id))
        return preferred + results.filter { !preferredSet.contains($0.id) }
    }

    var body: some View {
        let results = matches
        ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: 0) {
                searchField
                HStack {
                    Text(query.isEmpty ? "Cities" : "Search results")
                    Spacer()
                    Text("Local time")
                }
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(TideInk.secondary)
                .padding(.top, 13)
                .padding(.bottom, 6)
                Divider()
                if results.isEmpty {
                    VStack(spacing: 5) {
                        Text("No matching cities").font(.system(size: 16, weight: .medium, design: .serif))
                        Text("Try a city, country, or time zone.")
                            .font(.callout).foregroundStyle(TideInk.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    TimelineView(.everyMinute) { tick in
                        ScrollView(.vertical) {
                            LazyVStack(spacing: 1) {
                                ForEach(results) { location in
                                    ZoneResultRow(location: location, date: tick.date, uses24Hours: uses24Hours,
                                                  selected: selection == location.id) {
                                        selection = location.id
                                    }
                                    .id(location.id)
                                }
                            }
                            .padding(.vertical, 3)
                        }
                        .scrollIndicators(.hidden)
                        .scrollBounceBehavior(.basedOnSize)
                    }
                }
            }
            .onChange(of: query) {
                if let selection, !results.contains(where: { $0.id == selection }) { self.selection = nil }
                if let first = results.first { proxy.scrollTo(first.id, anchor: .top) }
            }
            .onKeyPress(.downArrow) { step(1, in: results, proxy: proxy) }
            .onKeyPress(.upArrow) { step(-1, in: results, proxy: proxy) }
        }
        .onAppear { searchFocused = true }
    }

    private var searchField: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(TideInk.teal)
            TextField("Search cities or time zones", text: $query)
                .font(.system(size: 14))
                .textFieldStyle(.plain)
                .focused($searchFocused)
                .accessibilityLabel("Search cities or time zones")
            if !query.isEmpty {
                Button {
                    query = ""
                    searchFocused = true
                } label: { Image(systemName: "xmark.circle.fill") }
                .buttonStyle(.plain)
                .foregroundStyle(TideInk.secondary)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 39)
        .background(TideInk.surface.opacity(0.72), in: RoundedRectangle(cornerRadius: 11))
        .overlay {
            RoundedRectangle(cornerRadius: 11)
                .strokeBorder(searchFocused ? TideInk.teal.opacity(0.62) : TideInk.rule)
                .allowsHitTesting(false)
        }
    }

    private func step(_ direction: Int, in results: [ZoneLocation], proxy: ScrollViewProxy) -> KeyPress.Result {
        guard !results.isEmpty else { return .ignored }
        let current = results.firstIndex { $0.id == selection }
        let index = current.map { min(max($0 + direction, 0), results.count - 1) } ?? 0
        selection = results[index].id
        proxy.scrollTo(results[index].id)
        return .handled
    }
}

private struct ZoneResultRow: View {
    let location: ZoneLocation
    let date: Date
    let uses24Hours: Bool
    let selected: Bool
    let choose: () -> Void
    @State private var hovering = false

    var body: some View {
        let reading = ClockReading(date: date, zone: location.timeZone, uses24Hours: uses24Hours)
        Button(action: choose) {
            HStack(spacing: 10) {
                CityStamp(identifier: location.id)
                    .frame(width: 31, height: 31)
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: location.city).font(.system(size: 14, weight: .semibold))
                    Text(verbatim: location.region).font(.system(size: 11)).foregroundStyle(TideInk.secondary)
                }
                .lineLimit(1)
                Spacer(minLength: 3)
                if selected {
                    Image(systemName: "checkmark").font(.system(size: 11, weight: .bold))
                        .foregroundStyle(TideInk.teal)
                }
                VStack(alignment: .trailing, spacing: 2) {
                    Text(verbatim: [reading.time, reading.period].compactMap { $0 }.joined(separator: " "))
                        .font(.system(size: 13, weight: .medium)).monospacedDigit()
                    Text(verbatim: ClockReading.utcOffset(location.timeZone, at: date))
                        .font(.system(size: 10)).foregroundStyle(TideInk.secondary)
                }
                .fixedSize()
            }
            .padding(.horizontal, 7)
            .frame(height: 49)
            .contentShape(Rectangle())
            .background(selected ? TideInk.tint : (hovering ? TideInk.tint.opacity(0.48) : .clear),
                        in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
