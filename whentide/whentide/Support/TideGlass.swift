import SwiftUI

extension View {
    /// Use platform control styles so contrast, transparency and keyboard focus follow macOS settings.
    @ViewBuilder
    func tideGlassButton(prominent: Bool = false) -> some View {
        if #available(macOS 26.0, *) {
            if prominent {
                self.buttonStyle(.glassProminent).tint(TideInk.teal)
            } else {
                self.buttonStyle(.glass).tint(nil)
            }
        } else if prominent {
            self.buttonStyle(.borderedProminent).tint(TideInk.teal)
        } else {
            self.buttonStyle(.bordered)
        }
    }
}
