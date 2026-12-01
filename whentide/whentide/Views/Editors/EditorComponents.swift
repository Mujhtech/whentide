import SwiftUI

struct EditorPage<Content: View, Footer: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    @ViewBuilder let footer: () -> Footer

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: title)
                .font(.system(size: 29, weight: .medium, design: .serif))
                .tracking(-1)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 11)
                .padding(.bottom, 15)
                .padding(.horizontal, 20)
            content()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(.horizontal, 20)
            Divider()
            footer()
                .padding(.horizontal, 20)
                .frame(height: 58)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(TideInk.text)
    }
}

struct EditorCaption: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(verbatim: title)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(TideInk.text)
    }
}

struct EditorActions: View {
    let actionTitle: String
    var canSave = true
    var busy = false
    var onDelete: (() -> Void)?
    let onCancel: () -> Void
    let onSave: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            if let onDelete {
                Button(role: .destructive, action: onDelete) {
                    Label("Remove", systemImage: "trash")
                        .font(.system(size: 12, weight: .medium))
                }
                .buttonStyle(.plain)
                .foregroundStyle(.red)
                .accessibilityLabel("Remove")
            }
            Spacer(minLength: 4)
            Button("Cancel", action: onCancel)
                .keyboardShortcut(.cancelAction)
                .tideGlassButton()
                .buttonBorderShape(.capsule)
            Button(action: onSave) {
                HStack(spacing: 6) {
                    if busy { ProgressView().controlSize(.mini) }
                    Text(actionTitle)
                        .font(.system(size: 12, weight: .semibold))
                }
                .padding(.horizontal, 4)
            }
            .keyboardShortcut(.defaultAction)
            .tideGlassButton(prominent: true)
            .buttonBorderShape(.capsule)
            .disabled(!canSave)
        }
        .controlSize(.large)
        .disabled(busy)
    }
}

struct EditorError: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.circle")
            .foregroundStyle(.red)
            .font(.callout)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
