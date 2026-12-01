# Whentide

Whentide is a compact macOS menu bar app for working across time zones. Keep a teammate’s city and time in your menu bar, group clocks by workspace, and schedule a reminder for 3:30 PM in New York while seeing when it will ring in Lagos.

## Install

Whentide runs on **macOS 15 or later** on Apple silicon and Intel Macs. The release is signed with Developer ID and notarized by Apple.

1. Download the universal ZIP from the [latest GitHub release](https://github.com/Mujhtech/whentide/releases/latest).
2. Unzip it, move **Whentide.app** to **Applications**, and open it.
3. Click the city and time beside the wave icon in your menu bar to open your clocks. To keep Whentide in the Dock too, enable **Show in Dock** in the **…** menu.

## Clocks, workspaces, and reminders

- Choose **Menu bar clock** to display local time or a saved city. Use **Choose another city…** to search the full catalog without adding that city to a workspace.
- Choose **Add city** to save a clock. The **Workspace** menu filters the list, and **Manage…** lets you create, rename, or remove workspaces. Removing a workspace keeps its clocks in **All cities**.
- Choose **Set reminder**, enter a title, and pick the city, date, and time. Whentide shows the local equivalent before you save. Allow notifications when macOS asks so the reminder can appear.

<img src="Preview/MenuBarLocation.png" width="310" alt="Choosing Tokyo as the menu bar clock in Whentide"> <img src="Preview/ReminderEditor.png" width="310" alt="Scheduling a New York reminder and previewing its time in Lagos">

## Desktop widgets

Control-click the Mac desktop, choose **Edit Widgets**, and search for **Whentide**. The small widget follows your menu bar city. The medium widget shows the first three distinct cities in your saved clocks. Both sizes also work in Notification Center and follow your 12- or 24-hour time setting.

<img src="Preview/Widgets.png" width="550" alt="Small widget showing Lagos and medium widget showing New York, London, and Kathmandu">

## Build from source

The app uses SwiftUI and WidgetKit. The release was built with Xcode 27.2. Open `whentide/whentide.xcodeproj` and run the `whentide` scheme, or run this from the repository root with Xcode selected as your command-line developer directory.

```sh
./script/build_and_run.sh --verify
```

When signing with your own Apple Developer team, select that team for the app and widget targets. Update their bundle identifiers and use the same team-prefixed App Group in [the entitlements](whentide/Configuration/AppGroups.entitlements) and [the widget snapshot](whentide/Shared/WidgetClockSnapshot.swift) so the widget can read your clocks.
