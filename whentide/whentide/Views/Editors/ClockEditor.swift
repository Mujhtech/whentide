import SwiftUI

struct ClockEditor: View {
    let store: TideStore
    let clock: WorldClock?
    private let onClose: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @State private var zoneID: String?
    @State private var workspaceID: String?
    @State private var errorMessage: String?
    @State private var replacingCity = false
    @State private var replacementID: String?

    init(store: TideStore, clock: WorldClock? = nil, initialWorkspaceID: String? = nil,
         onClose: (() -> Void)? = nil) {
        self.store = store
        self.clock = clock
        self.onClose = onClose
        if let clock {
            _workspaceID = State(initialValue: clock.workspaceID)
        } else {
            _workspaceID = State(initialValue: initialWorkspaceID ?? store.workspaces.first?.id)
        }
        _zoneID = State(initialValue: clock?.zoneID)
    }

    var body: some View {
        Group {
            if replacingCity {
                EditorPage(title: "Change city") {
                    ZoneSearchList(selection: $replacementID, preferredIDs: [zoneID].compactMap { $0 })
                } footer: {
                    EditorActions(actionTitle: "Use city", canSave: replacementID != nil,
                                  onCancel: { replacingCity = false }, onSave: {
                        zoneID = replacementID
                        replacingCity = false
                    })
                }
            } else {
                EditorPage(title: clock == nil ? "Add city" : "Edit city") {
                    VStack(alignment: .leading, spacing: 0) {
                        if clock != nil, let zoneID {
                            CityPostcard(zoneID: zoneID)
                            HStack(spacing: 8) {
                                VStack(alignment: .leading, spacing: 4) {
                                    EditorCaption("Time zone")
                                    Text(verbatim: TimeZone(identifier: zoneID)?.localizedName(for: .generic, locale: .current) ?? zoneID)
                                        .font(.system(size: 12))
                                        .foregroundStyle(TideInk.secondary)
                                        .lineLimit(1)
                                        .help(zoneID)
                                }
                                Spacer(minLength: 4)
                                Button("Change city…") {
                                    replacementID = zoneID
                                    replacingCity = true
                                }
                                .tideGlassButton()
                                .buttonBorderShape(.capsule)
                            }
                            .padding(.vertical, 15)
                        } else {
                            ZoneSearchList(selection: $zoneID, preferredIDs: preferredIDs)
                        }
                        Divider()
                        workspacePicker
                        if let errorMessage {
                            EditorError(message: errorMessage).padding(.bottom, 8)
                        }
                    }
                } footer: {
                    EditorActions(actionTitle: clock == nil ? "Add city" : "Save changes",
                                  canSave: zoneID != nil, onDelete: clock.map { clock in
                        {
                            store.removeClock(clock)
                            close()
                        }
                    }, onCancel: close, onSave: save)
                }
            }
        }
        .onChange(of: zoneID) { errorMessage = nil }
        .onChange(of: workspaceID) { errorMessage = nil }
        .onChange(of: store.workspaces) {
            if let workspaceID, !store.workspaces.contains(where: { $0.id == workspaceID }) {
                self.workspaceID = nil
            }
        }
    }

    private var workspacePicker: some View {
        HStack(spacing: 7) {
            Image(systemName: "folder")
                .font(.system(size: 13)).foregroundStyle(TideInk.teal)
            EditorCaption("Workspace")
            Spacer(minLength: 4)
            Picker("Workspace", selection: $workspaceID) {
                Text("No workspace").tag(String?.none)
                ForEach(store.workspaces) { workspace in
                    Text(verbatim: workspace.name).tag(Optional(workspace.id))
                }
            }
            .pickerStyle(.menu).labelsHidden().lineLimit(1)
            .frame(maxWidth: 190, alignment: .trailing)
        }
        .frame(height: 49)
    }

    private var preferredIDs: [String] {
        let existing = Set(store.clocks.filter { $0.workspaceID == workspaceID }.map(\.zoneID))
        return Array(ZoneCatalog.search("").lazy.map(\.id).filter { !existing.contains($0) }.prefix(4))
    }

    private func save() {
        guard let zoneID else { return }
        do {
            if let clock {
                try store.updateClock(clock, zoneID: zoneID, workspaceID: workspaceID)
            } else {
                try store.addClock(zoneID: zoneID, workspaceID: workspaceID)
            }
            close()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func close() {
        if let onClose { onClose() } else { dismiss() }
    }
}
