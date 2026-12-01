import SwiftUI

struct ReminderTray: View {
    let next: TideReminder?
    let uses24Hours: Bool
    let browse: () -> Void
    let add: () -> Void

    var body: some View {
        Group {
            if #available(macOS 26.0, *) {
                GlassEffectContainer(spacing: 7) { actions }
            } else {
                actions
            }
        }
        .padding(.horizontal, 17)
        .frame(height: 62)
    }

    private var actions: some View {
        HStack(spacing: 8) {
            Button(action: browse) {
                HStack(spacing: 9) {
                    Image(systemName: "bell").font(.system(size: 16, weight: .medium))
                        .foregroundStyle(TideInk.teal)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Reminders")
                            .font(.system(size: 14, weight: .medium, design: .serif))
                        Text(verbatim: summary)
                            .lineLimit(1)
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 2)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 8, weight: .semibold)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity)
                .frame(height: 35)
                .contentShape(Rectangle())
            }
            .tideGlassButton()
            .buttonBorderShape(.capsule)
            .help("View all reminders")
            Button(action: add) {
                Label("Set reminder", systemImage: "plus")
                    .font(.system(size: 11, weight: .semibold))
                    .padding(.horizontal, 2)
                    .frame(height: 28)
            }
            .tideGlassButton(prominent: true)
            .buttonBorderShape(.capsule)
            .keyboardShortcut("r", modifiers: [.command, .shift])
        }
    }

    private var summary: String {
        guard let next else { return "No upcoming reminders" }
        return next.title + " · " + reminderTime(next, uses24Hours: uses24Hours) + " " + next.city
    }
}

struct ReminderBoard: View {
    let reminders: [TideReminder]
    let uses24Hours: Bool
    let now: Date
    let back: () -> Void
    let add: () -> Void
    let edit: (TideReminder) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Button(action: back) { Label("World clocks", systemImage: "chevron.left") }
                .buttonStyle(.plain).foregroundStyle(TideInk.teal).font(.system(size: 12, weight: .medium))
                .keyboardShortcut(.escape, modifiers: [])
            HStack {
                Text("Reminders").font(.system(size: 29, weight: .medium, design: .serif)).tracking(-0.8)
                Spacer()
                Button(action: add) { Label("Set reminder", systemImage: "plus") }
                    .tideGlassButton(prominent: true)
            }
            if reminders.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "bell").font(.system(size: 30, weight: .light))
                        .foregroundStyle(TideInk.teal)
                        .frame(width: 64, height: 64).background(TideInk.tint, in: Circle())
                    Text("No reminders yet").font(.system(size: 21, design: .serif))
                    Text("Choose a city and the time you want to be reminded.")
                        .font(.system(size: 12)).foregroundStyle(TideInk.secondary).multilineTextAlignment(.center)
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        section("Upcoming", items: reminders.filter { $0.date > now })
                        section("Past", items: reminders.filter { $0.date <= now }.reversed())
                    }
                }
            }
        }
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private func section(_ title: String, items: [TideReminder]) -> some View {
        if !items.isEmpty {
            Text(verbatim: title.uppercased()).font(.system(size: 10, weight: .medium, design: .monospaced))
                .tracking(1.2).foregroundStyle(TideInk.secondary).padding(.vertical, 8)
            ForEach(items) { reminder in
                Button { edit(reminder) } label: {
                    HStack(spacing: 9) {
                        Image(systemName: "bell").foregroundStyle(TideInk.teal)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(verbatim: reminder.title).lineLimit(1).font(.system(size: 14, weight: .medium))
                            Text(verbatim: ZoneCatalog.city(for: reminder.zoneID)).font(.system(size: 11))
                                .foregroundStyle(TideInk.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(verbatim: reminderTime(reminder, uses24Hours: uses24Hours)).monospacedDigit()
                            Text(reminder.date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted, timeZone: reminder.timeZone)))
                                .font(.system(size: 10)).foregroundStyle(TideInk.secondary)
                        }
                    }.padding(.vertical, 11).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Divider()
            }
        }
    }
}

private func reminderTime(_ reminder: TideReminder, uses24Hours: Bool) -> String {
    let reading = ClockReading(date: reminder.date, zone: reminder.timeZone, uses24Hours: uses24Hours)
    return [reading.time, reading.period].compactMap { $0 }.joined(separator: " ")
}
