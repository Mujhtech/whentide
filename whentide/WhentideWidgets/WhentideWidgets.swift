import SwiftUI
import WidgetKit

@main
struct WhentideWidgets: WidgetBundle {
    var body: some Widget {
        WorldClocksWidget()
    }
}

struct WorldClocksEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetClockSnapshot
}

struct WorldClocksProvider: TimelineProvider {
    func placeholder(in context: Context) -> WorldClocksEntry {
        WorldClocksEntry(date: .now, snapshot: WidgetClockSnapshot(
            menuBarZoneID: "Africa/Lagos",
            savedZoneIDs: ["America/New_York", "Europe/London", "Asia/Tokyo"]
        ))
    }

    func getSnapshot(in context: Context, completion: @escaping (WorldClocksEntry) -> Void) {
        if let snapshot = WidgetClockSnapshot.load() {
            completion(WorldClocksEntry(date: .now, snapshot: snapshot))
        } else if context.isPreview {
            completion(placeholder(in: context))
        } else {
            completion(WorldClocksEntry(date: .now, snapshot: WidgetClockSnapshot()))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WorldClocksEntry>) -> Void) {
        let entry = WorldClocksEntry(date: .now, snapshot: WidgetClockSnapshot.load() ?? WidgetClockSnapshot())
        // The system renders the live clock labels. Refresh the saved settings occasionally
        // as a fallback to the app's reload request when the user changes a clock.
        completion(Timeline(entries: [entry], policy: .after(entry.date.addingTimeInterval(6 * 3600))))
    }
}

struct WorldClocksWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetClockSnapshot.kind, provider: WorldClocksProvider()) { entry in
            WorldClocksWidgetView(entry: entry)
        }
        .configurationDisplayName("World clocks")
        .description("See your menu bar city in the small widget or up to three saved clocks in the medium widget.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}
