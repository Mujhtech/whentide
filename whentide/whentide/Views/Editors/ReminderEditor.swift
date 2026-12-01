import SwiftUI

struct ReminderEditor: View {
    let store: TideStore
    let reminder: TideReminder?
    private let onClose: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @AppStorage("whentide.uses24Hours") private var uses24Hours = false
    @State private var title: String
    @State private var date: Date
    @State private var zoneID: String
    @State private var choosingZone = false
    @State private var selectedZoneID: String?
    @State private var busy = false
    @State private var errorMessage: String?
    @FocusState private var titleFocused: Bool

    init(store: TideStore, reminder: TideReminder? = nil,
         initialZoneID: String = TimeZone.current.identifier,
         onClose: (() -> Void)? = nil) {
        self.store = store
        self.reminder = reminder
        self.onClose = onClose
        let startingZoneID = reminder?.zoneID ?? initialZoneID
        _zoneID = State(initialValue: startingZoneID)
        _title = State(initialValue: reminder?.title ?? "")
        var calendar = Calendar.current
        calendar.timeZone = TimeZone(identifier: startingZoneID) ?? .current
        let nextHour = calendar.dateInterval(of: .hour, for: .now)?.end
        _date = State(initialValue: reminder?.date ?? nextHour ?? .now.addingTimeInterval(3_600))
    }

    private var timeZone: TimeZone { TimeZone(identifier: zoneID) ?? .current }

    var body: some View {
        Group {
            if choosingZone {
                EditorPage(title: "Choose a time zone") {
                    ZoneSearchList(selection: $selectedZoneID, preferredIDs: preferredIDs)
                } footer: {
                    EditorActions(actionTitle: "Use time zone", canSave: selectedZoneID != nil) {
                        choosingZone = false
                    } onSave: {
                        if let selectedZoneID {
                            changeZone(to: selectedZoneID)
                            choosingZone = false
                        }
                    }
                }
            } else {
                EditorPage(title: reminder == nil ? "New reminder" : "Edit reminder") {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            titleField
                            scheduleCard
                            if let errorMessage { EditorError(message: errorMessage) }
                        }
                        .padding(.vertical, 2)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                } footer: {
                    EditorActions(
                        actionTitle: reminder == nil ? "Set reminder" : "Save changes",
                        canSave: !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                        busy: busy,
                        onDelete: reminder.map { reminder in
                            {
                                store.removeReminder(reminder)
                                close()
                            }
                        },
                        onCancel: close, onSave: { Task { await save() } }
                    )
                }
            }
        }
        .interactiveDismissDisabled(busy)
        .onAppear { titleFocused = reminder == nil }
        .onChange(of: date) { errorMessage = nil }
        .onChange(of: title) { errorMessage = nil }
    }

    private var titleField: some View {
        HStack(spacing: 10) {
            Image(systemName: "bell")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(TideInk.teal)
            TextField("Remind me to…", text: $title)
                .textFieldStyle(.plain)
                .font(.system(size: 16, weight: .medium))
                .focused($titleFocused)
                .accessibilityLabel("Reminder title")
        }
        .padding(.horizontal, 13)
        .frame(height: 43)
        .background(TideInk.surface.opacity(0.7), in: RoundedRectangle(cornerRadius: 11))
        .overlay {
            RoundedRectangle(cornerRadius: 11)
                .strokeBorder(titleFocused ? TideInk.teal.opacity(0.65) : TideInk.rule)
                .allowsHitTesting(false)
        }
        .disabled(busy)
    }

    private var city: String { ZoneCatalog.city(for: zoneID) }

    private var scheduleCard: some View {
        VStack(spacing: 0) {
            ReminderCityHeader(zoneID: zoneID, date: date) {
                selectedZoneID = zoneID
                choosingZone = true
            }
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Date", systemImage: "calendar")
                    Spacer(minLength: 4)
                    DatePicker("Date in \(city)", selection: $date, displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .labelsHidden()
                        .environment(\.timeZone, timeZone)
                }
                dayShortcuts
                Divider()
                HStack {
                    Label("Time", systemImage: "clock")
                    Spacer(minLength: 4)
                    DatePicker("Time in \(city)", selection: $date, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.field)
                        .labelsHidden()
                        .environment(\.timeZone, timeZone)
                        .environment(\.locale, timeInputLocale)
                }
            }
            .font(.system(size: 13, weight: .medium))
            .controlSize(.regular)
            .padding(.horizontal, 15)
            .padding(.vertical, 12)
            summary
        }
        .frame(maxWidth: .infinity)
        .background(TideInk.surface.opacity(0.75))
        .clipShape(RoundedRectangle(cornerRadius: 13))
        .overlay {
            RoundedRectangle(cornerRadius: 13)
                .strokeBorder(TideInk.rule.opacity(0.85)).allowsHitTesting(false)
        }
        .disabled(busy)
    }

    private var zoneCalendar: Calendar {
        var calendar = Calendar.autoupdatingCurrent
        calendar.timeZone = timeZone
        return calendar
    }

    private var timeInputLocale: Locale {
        var components = Locale.Components(locale: .autoupdatingCurrent)
        components.hourCycle = uses24Hours ? .zeroToTwentyThree : .oneToTwelve
        return Locale(components: components)
    }

    private var dayShortcuts: some View {
        TimelineView(.everyMinute) { tick in
            let calendar = zoneCalendar
            let today = calendar.startOfDay(for: tick.date)
            HStack(spacing: 6) {
                dayButton("Today", day: today)
                if let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) {
                    dayButton("Tomorrow", day: tomorrow)
                }
            }
        }
    }

    private func dayButton(_ label: String, day: Date) -> some View {
        let calendar = zoneCalendar
        let selected = calendar.isDate(date, inSameDayAs: day)
        return Button {
            let time = calendar.dateComponents([.hour, .minute], from: date)
            if let revised = calendar.date(bySettingHour: time.hour ?? 0, minute: time.minute ?? 0,
                                           second: 0, of: day, matchingPolicy: .nextTimePreservingSmallerComponents) {
                date = revised
            }
        } label: {
            Text(verbatim: label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(selected ? TideInk.teal : TideInk.secondary)
                .padding(.horizontal, 10)
                .frame(height: 23)
                .background(selected ? TideInk.tint : .clear, in: Capsule())
                .overlay { Capsule().strokeBorder(selected ? .clear : TideInk.rule) }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var summary: some View {
        let home = TimeZone.autoupdatingCurrent
        let inHomeCity = zoneID == home.identifier
        return HStack(spacing: 9) {
            Image(systemName: inHomeCity ? "bell" : "house")
                .font(.system(size: 13, weight: .medium))
            Text(verbatim: inHomeCity ? (date > .now ? "Rings" : "Scheduled") : "In " + ZoneCatalog.city(for: home.identifier))
                .font(.system(size: 12, weight: .semibold)).lineLimit(1)
            Spacer(minLength: 3)
            if inHomeCity {
                TimelineView(.everyMinute) { _ in
                    Text(verbatim: date.formatted(.relative(presentation: .numeric)))
                }
            } else {
                Text(verbatim: displayDate(in: home) + " · " + displayTime(in: home))
            }
        }
        .font(.system(size: 12, weight: .medium))
        .foregroundStyle(TideInk.teal)
        .padding(.horizontal, 15)
        .frame(minHeight: 43)
        .background(TideInk.tint.opacity(0.64))
        .overlay(alignment: .top) {
            Canvas { context, size in
                var line = Path()
                line.move(to: .zero)
                line.addLine(to: CGPoint(x: size.width, y: 0))
                context.stroke(line, with: .color(TideInk.teal.opacity(0.3)), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            }
            .frame(height: 1)
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private func displayTime(in zone: TimeZone) -> String {
        let reading = ClockReading(date: date, zone: zone, uses24Hours: uses24Hours)
        return [reading.time, reading.period].compactMap { $0 }.joined(separator: " ")
    }

    private func displayDate(in zone: TimeZone) -> String {
        var style = Date.FormatStyle.dateTime.weekday(.abbreviated).day().month(.abbreviated)
        style.timeZone = zone
        return date.formatted(style)
    }

    private var preferredIDs: [String] {
        var seen = Set<String>()
        return ([zoneID, TimeZone.current.identifier] + store.clocks.map(\.zoneID))
            .filter { seen.insert($0).inserted }
    }

    private func changeZone(to newZoneID: String) {
        guard let newZone = TimeZone(identifier: newZoneID), newZoneID != zoneID else { return }
        // A reminder entered as 9 AM stays at 9 AM when its city changes.
        var calendar = Calendar.current
        calendar.timeZone = timeZone
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        calendar.timeZone = newZone
        if let revised = calendar.date(from: components) { date = revised }
        zoneID = newZoneID
        errorMessage = nil
    }

    private func save() async {
        guard !busy else { return }
        guard date > .now else {
            errorMessage = "Choose a date and time in the future."
            return
        }
        busy = true
        defer { busy = false }
        do {
            try await store.saveReminder(id: reminder?.id, title: title, date: date, zoneID: zoneID)
            close()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func close() {
        if let onClose { onClose() } else { dismiss() }
    }
}
