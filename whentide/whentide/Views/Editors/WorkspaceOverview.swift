import SwiftUI

struct WorkspaceOverview: View {
    let cityCount: Int
    let workspaceCount: Int
    let isSelected: Bool
    let open: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: open) {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text("All cities")
                            .font(.system(size: 27, weight: .medium, design: .serif))
                            .tracking(-0.8)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                            .opacity(0.8)
                    }
                    Text(verbatim: summary)
                        .font(.system(size: 12))
                        .foregroundStyle(TideInk.cream.opacity(0.85))
                }
                .padding(.leading, 17)
                .frame(maxWidth: .infinity, alignment: .leading)
                AtlasGlobe()
                    .frame(width: 132, height: 125)
                    .frame(width: 133, height: 97)
                    .padding(.trailing, 11)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(TideInk.cream)
            .frame(height: 97)
            .background(LinearGradient(colors: [Color(red: 0.10, green: 0.23, blue: 0.23),
                                                Color(red: 0.14, green: 0.32, blue: 0.31)],
                                       startPoint: .leading, endPoint: .trailing))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(TideInk.cream.opacity(hovering ? 0.65 : 0.12), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .accessibilityLabel("All cities")
        .accessibilityValue(summary)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .help("Show all saved clocks")
    }

    private var summary: String {
        let cities = cityCount == 1 ? "1 clock" : "\(cityCount) clocks"
        let workspaces = workspaceCount == 1 ? "1 workspace" : "\(workspaceCount) workspaces"
        return cities + " · " + workspaces
    }
}
