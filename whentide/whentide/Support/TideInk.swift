import SwiftUI

enum TideInk {
    static let surface = adaptive(0xFDFBF6, 0x29312E)
    static let text = adaptive(0x243D36, 0xF1EEE3)
    static let secondary = adaptive(0x626E62, 0xB1BBB0)
    static let teal = adaptive(0x245E50, 0x9BD1B9)
    static let tint = adaptive(0xE1EAE0, 0x354B40)
    static let rule = adaptive(0xDCDDD1, 0x414B42)
    static let button = Color(red: 0.12, green: 0.31, blue: 0.26)
    static let cream = Color(red: 0.98, green: 0.95, blue: 0.85)

    private static func adaptive(_ light: Int, _ dark: Int) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let rgb = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: CGFloat((rgb >> 16) & 255) / 255,
                           green: CGFloat((rgb >> 8) & 255) / 255,
                           blue: CGFloat(rgb & 255) / 255, alpha: 1)
        })
    }
}

struct TideMark: View {
    var body: some View {
        Canvas { context, size in
            let width = size.width
            let unit = width / 32
            context.scaleBy(x: unit, y: size.height / 32)
            context.fill(Path(ellipseIn: CGRect(x: 0, y: 0, width: 32, height: 32)), with: .color(TideInk.button))
            var sun = Path()
            sun.addArc(center: CGPoint(x: 16, y: 16), radius: 6,
                       startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
            context.stroke(sun, with: .color(TideInk.cream), lineWidth: 1.65)
            for y: CGFloat in [17.0, 21.0] {
                var wave = Path()
                wave.move(to: CGPoint(x: 5, y: y))
                wave.addQuadCurve(to: CGPoint(x: 16, y: y), control: CGPoint(x: 10.5, y: y - 3.6))
                wave.addQuadCurve(to: CGPoint(x: 27, y: y), control: CGPoint(x: 21.5, y: y + 3.6))
                context.stroke(wave, with: .color(TideInk.cream),
                               style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
            }
        }
        .accessibilityHidden(true)
    }
}
