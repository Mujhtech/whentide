import SwiftUI

struct WorkspaceManager: View {
    let store: TideStore
    let selectedWorkspaceID: String?
    let select: (String?) -> Void
    let onClose: () -> Void

    private enum Action: Equatable {
        case create, rename(String), remove(String)

        var workspaceID: String? {
            switch self {
            case .create: nil
            case .rename(let id), .remove(let id): id
            }
        }
    }

    @State private var action: Action?
    @State private var draft = ""
    @State private var error: String?

    var body: some View {
        let groups = Dictionary(grouping: store.clocks, by: \.workspaceID)
        ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: 0) {
                header
                ScrollView(.vertical) {
                    VStack(alignment: .leading, spacing: 0) {
                        Group {
                            if action == .create {
                                nameEditor(isNew: true)
                            } else {
                                WorkspaceOverview(cityCount: store.clocks.count,
                                                  workspaceCount: store.workspaces.count,
                                                  isSelected: selectedWorkspaceID == nil) { open(nil) }
                            }
                        }
                        .id("overview")

                        if store.workspaces.isEmpty {
                            if action != .create { emptyState }
                        } else {
                            LazyVStack(alignment: .leading, spacing: 0) {
                                ForEach(store.workspaces) { workspace in
                                    VStack(alignment: .leading, spacing: 0) {
                                        row(workspace, clocks: groups[workspace.id] ?? [])
                                        if workspace.id != store.workspaces.last?.id {
                                            Rectangle().fill(TideInk.rule.opacity(0.8))
                                                .frame(height: 1)
                                                .padding(.leading, 72)
                                        }
                                    }
                                    .id(workspace.id)
                                }
                            }
                            .padding(.top, 10)
                        }
                    }
                    .padding(.horizontal, 19)
                    .padding(.bottom, 14)
                }
                .scrollBounceBehavior(.basedOnSize)
                .onChange(of: action) { _, newAction in
                    guard let newAction else { return }
                    proxy.scrollTo(newAction.workspaceID ?? "overview",
                                   anchor: newAction == .create ? .top : .center)
                }
                .onChange(of: store.workspaces.map(\.id)) { previous, current in
                    if let id = action?.workspaceID, !current.contains(id) { endAction() }
                    if let selectedWorkspaceID, !previous.contains(selectedWorkspaceID),
                       current.contains(selectedWorkspaceID) {
                        proxy.scrollTo(selectedWorkspaceID, anchor: .bottom)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(TideInk.text)
        .onChange(of: draft) { error = nil }
        .onExitCommand {
            if action == nil { onClose() } else { endAction() }
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Button(action: onClose) {
                Image(systemName: "chevron.left").font(.system(size: 12, weight: .semibold))
                    .frame(width: 15, height: 19)
            }
            .tideGlassButton()
            .buttonBorderShape(.circle)
            .keyboardShortcut(action == nil ? .cancelAction : nil)
            .accessibilityLabel("Back")
            .help("Back")
            Text("Workspaces")
                .font(.system(size: 27, weight: .medium, design: .serif))
                .tracking(-1)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 4)
            Button("New workspace", systemImage: "plus") { begin(.create) }
                .tideGlassButton(prominent: true)
                .buttonBorderShape(.capsule)
                .controlSize(.regular)
                .keyboardShortcut("n", modifiers: .command)
                .disabled(action == .create)
        }
        .padding(.horizontal, 19)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    @ViewBuilder
    private func row(_ workspace: ClockWorkspace, clocks: [WorldClock]) -> some View {
        if action == .rename(workspace.id) {
            nameEditor(isNew: false)
                .padding(.vertical, 6)
        } else if action == .remove(workspace.id) {
            removal(workspace, hasClocks: !clocks.isEmpty)
                .padding(.vertical, 6)
        } else {
            WorkspaceListRow(workspace: workspace, clocks: clocks,
                             isSelected: workspace.id == selectedWorkspaceID,
                             open: { open(workspace.id) },
                             rename: { begin(.rename(workspace.id), name: workspace.name) },
                             remove: { begin(.remove(workspace.id)) })
        }
    }

    private var emptyState: some View {
        VStack(spacing: 7) {
            Image(systemName: "folder").font(.system(size: 25, weight: .light)).foregroundStyle(TideInk.teal)
            Text("No workspaces yet").font(.system(size: 20, design: .serif))
            Text("Create a workspace to keep related cities together.")
                .font(.callout).foregroundStyle(TideInk.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 46)
    }

    private func nameEditor(isNew: Bool) -> some View {
        WorkspaceNameEditor(isNew: isNew, name: $draft, error: error, cancel: endAction, save: saveName)
    }

    private func removal(_ workspace: ClockWorkspace, hasClocks: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Remove “\(workspace.name)”?")
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(2)
            if hasClocks {
                Text("Its clocks will stay in All cities.")
                    .font(.callout)
                    .foregroundStyle(TideInk.secondary)
            }
            HStack {
                Spacer()
                Button("Cancel", action: endAction)
                    .keyboardShortcut(.cancelAction)
                    .tideGlassButton()
                Button("Remove", role: .destructive) {
                    store.removeWorkspace(workspace.id)
                    endAction()
                }
                .buttonStyle(.bordered)
            }
            .controlSize(.regular)
        }
        .padding(12)
        .background(TideInk.surface.opacity(0.65), in: RoundedRectangle(cornerRadius: 10))
    }

    private func open(_ id: String?) {
        select(id)
        onClose()
    }

    private func begin(_ action: Action, name: String = "") {
        draft = name
        error = nil
        self.action = action
    }

    private func endAction() {
        action = nil
        error = nil
        draft = ""
    }

    private func saveName() {
        do {
            switch action {
            case .create:
                let workspace = try store.addWorkspace(named: draft)
                select(workspace.id)
            case .rename(let id):
                try store.renameWorkspace(id, to: draft)
            default:
                return
            }
            endAction()
        } catch {
            self.error = error.localizedDescription
        }
    }
}

private struct WorkspaceNameEditor: View {
    let isNew: Bool
    @Binding var name: String
    let error: String?
    let cancel: () -> Void
    let save: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(isNew ? "New workspace" : "Rename workspace")
                .font(.system(size: 15, weight: .semibold))
            TextField("Workspace name", text: $name)
                .textFieldStyle(.roundedBorder)
                .controlSize(.large)
                .focused($focused)
                .accessibilityLabel(isNew ? "New workspace name" : "Workspace name")
                .onSubmit { if !isBlank { save() } }
            if let error { EditorError(message: error) }
            HStack(spacing: 8) {
                Spacer()
                Button("Cancel", action: cancel)
                    .keyboardShortcut(.cancelAction)
                    .tideGlassButton()
                Button(isNew ? "Create" : "Save", action: save)
                    .tideGlassButton(prominent: true)
                    .disabled(isBlank)
            }
            .buttonBorderShape(.capsule)
        }
        .padding(12)
        .background(TideInk.surface.opacity(0.65), in: RoundedRectangle(cornerRadius: 11))
        .overlay { RoundedRectangle(cornerRadius: 11).strokeBorder(TideInk.rule) }
        .onAppear { focused = true }
    }

    private var isBlank: Bool { name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
}
