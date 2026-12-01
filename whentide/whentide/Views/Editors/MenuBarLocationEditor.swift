import SwiftUI

struct MenuBarLocationEditor: View {
    @State private var selection: String?
    private let preferredIDs: [String]
    private let onCancel: () -> Void
    private let onSelect: (String) -> Void

    init(initialZoneID: String?, preferredIDs: [String],
         onCancel: @escaping () -> Void, onSelect: @escaping (String) -> Void) {
        let selectedID = initialZoneID.flatMap { ZoneCatalog.location(for: $0)?.id }
        _selection = State(initialValue: selectedID)
        var seen = Set<String>()
        self.preferredIDs = ([selectedID].compactMap { $0 } + preferredIDs)
            .filter { seen.insert($0).inserted }
        self.onCancel = onCancel
        self.onSelect = onSelect
    }

    var body: some View {
        EditorPage(title: "Menu bar clock") {
            ZoneSearchList(selection: $selection, preferredIDs: preferredIDs)
        } footer: {
            EditorActions(actionTitle: "Show in menu bar", canSave: selection != nil,
                          onCancel: onCancel, onSave: {
                if let selection { onSelect(selection) }
            })
        }
    }
}
