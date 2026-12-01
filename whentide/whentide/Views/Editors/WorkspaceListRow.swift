import SwiftUI

struct WorkspaceListRow: View {
    let workspace: ClockWorkspace
    let clocks: [WorldClock]
    let isSelected: Bool
    let open: () -> Void
    let rename: () -> Void
    let remove: () -> Void
    @State private var hovering = false

    var body: some View {
        HStack(spacing: 3) {
            Button(action: open) {
                HStack(spacing: 10) {
                    WorkspaceStamps(clocks: clocks)
                        .frame(width: 61, height: 54)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(verbatim: workspace.name)
                            .font(.system(size: 16, weight: .semibold))
                        Text(verbatim: cities)
                            .font(.system(size: 12))
                            .foregroundStyle(TideInk.secondary)
                    }
                    .lineLimit(1)
                    Spacer(minLength: 2)
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(TideInk.teal)
                            .accessibilityHidden(true)
                    }
                }
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: workspace.name))
            .accessibilityValue(Text(verbatim: cities))
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .help("Show clocks in " + workspace.name)
            Menu { actions } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(TideInk.secondary)
                    .frame(width: 27, height: 27)
                    .contentShape(Rectangle())
            }
            .fixedSize()
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .accessibilityLabel("Actions for " + workspace.name)
            .help("Actions for " + workspace.name)
        }
        .padding(.trailing, 3)
        .background(hovering ? TideInk.tint.opacity(0.5) : Color.clear, in: RoundedRectangle(cornerRadius: 9))
        .onHover { hovering = $0 }
        .contextMenu { actions }
    }

    @ViewBuilder private var actions: some View {
        Button("Rename…", systemImage: "pencil", action: rename)
        Divider()
        Button("Remove…", systemImage: "trash", role: .destructive, action: remove)
    }

    private var cities: String {
        guard !clocks.isEmpty else { return "No cities yet" }
        let names = clocks.prefix(2).map(\.city).joined(separator: ", ")
        return clocks.count > 2 ? names + " +\(clocks.count - 2)" : names
    }
}

private struct WorkspaceStamps: View {
    let clocks: [WorldClock]

    var body: some View {
        ZStack {
            if let first = clocks.first {
                if clocks.count > 1 {
                    stamp(clocks[1])
                        .rotationEffect(.degrees(9))
                        .offset(x: 7, y: -3)
                }
                stamp(first)
                    .rotationEffect(.degrees(clocks.count > 1 ? -7 : -3))
                    .offset(x: clocks.count > 1 ? -5 : 0, y: clocks.count > 1 ? 2 : 0)
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(TideInk.tint.opacity(0.65))
                    .frame(width: 44, height: 40)
                    .overlay {
                        Image(systemName: "folder")
                            .font(.system(size: 20, weight: .light))
                            .foregroundStyle(TideInk.teal)
                    }
            }
        }
        .allowsHitTesting(false)
    }

    private func stamp(_ clock: WorldClock) -> some View {
        CityIllustration(identifier: clock.zoneID)
            .frame(width: 36, height: 36)
            .clipShape(RoundedRectangle(cornerRadius: 2))
            .padding(2)
            .background(TideInk.surface, in: RoundedRectangle(cornerRadius: 4))
            .overlay { RoundedRectangle(cornerRadius: 4).strokeBorder(.black.opacity(0.12), lineWidth: 0.6) }
            .shadow(color: .black.opacity(0.10), radius: 1, y: 1)
    }
}
