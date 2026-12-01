import SwiftUI

struct CityStamp: View {
    let identifier: String

    var body: some View {
        CityIllustration(identifier: identifier)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(Color.black.opacity(0.07), lineWidth: 0.65)
            }
            .aspectRatio(1, contentMode: .fit)
            .accessibilityHidden(true)
            .allowsHitTesting(false)
    }
}

struct CityIllustration: View {
    private let identifier: String

    init(identifier: String) {
        // Saved clocks can use legacy spellings for the same place.
        self.identifier = switch identifier {
        case "US/Eastern": "America/New_York"
        case "US/Pacific", "US/Pacific-New": "America/Los_Angeles"
        case "GB", "GB-Eire", "Europe/Belfast": "Europe/London"
        case "Japan": "Asia/Tokyo"
        case "Australia/NSW": "Australia/Sydney"
        case "Asia/Katmandu": "Asia/Kathmandu"
        case "Asia/Calcutta": "Asia/Kolkata"
        case "Europe/Kiev": "Europe/Kyiv"
        case "GMT", "UCT", "Zulu", "Universal", "Greenwich": "UTC"
        default: identifier.hasPrefix("Etc/") ? "UTC" : identifier
        }
    }

    var paper: Color {
        switch identifier {
        case "America/New_York": Color(red: 0.760, green: 0.839, blue: 0.854)
        case "Europe/London": Color(red: 0.886, green: 0.837, blue: 0.700)
        case "Asia/Tokyo": Color(red: 0.919, green: 0.792, blue: 0.739)
        case "Africa/Lagos": Color(red: 0.949, green: 0.813, blue: 0.655)
        case "UTC": Color(red: 0.795, green: 0.845, blue: 0.764)
        default: CityLandmark(rawValue: identifier)?.paper ?? CityLandscape(identifier: identifier).paper
        }
    }

    var body: some View {
        Canvas { context, size in
            let plate = PrintPlate(context, size: size, designWidth: 46, designHeight: 46)
            switch identifier {
            case "America/New_York": newYork(on: plate)
            case "Europe/London": london(on: plate)
            case "Asia/Tokyo": tokyo(on: plate)
            case "Africa/Lagos": lagos(on: plate)
            case "UTC": globe(on: plate)
            default:
                if let landmark = CityLandmark(rawValue: identifier) {
                    landmark.draw(on: plate)
                } else {
                    CityLandscape(identifier: identifier).draw(on: plate)
                }
            }
        }
        .clipped()
    }

    private func newYork(on p: PrintPlate) {
        let far = Color(red: 0.526, green: 0.658, blue: 0.705)
        let ink = Color(red: 0.203, green: 0.336, blue: 0.397)
        let glint = Color(red: 0.923, green: 0.901, blue: 0.807)
        p.rectangle(0, 0, 46, 46, paper)
        p.circle(12.3, 11.4, radius: 5.6, glint)
        p.line([(0, 20.5), (12, 20.5)], glint, width: 0.65)
        p.line([(34, 15.4), (43, 15.4)], glint, width: 0.65)
        p.polygon([(0, 33), (0, 23), (3, 23), (3, 21), (6, 21), (6, 30),
                   (9, 30), (9, 17), (14, 17), (14, 21), (16, 21), (16, 31),
                   (29, 31), (29, 15), (33, 15), (33, 19), (35, 19), (35, 26),
                   (38, 26), (38, 21), (44, 21), (44, 24), (46, 24), (46, 39), (0, 39)], far)
        // Stepped setbacks and a tall central mast give the Empire State its profile.
        p.polygon([(15, 36), (15, 25), (18, 25), (18, 19), (19.6, 19),
                   (19.6, 15), (21, 15), (21, 11), (22.7, 10), (23.3, 5.4),
                   (24, 10), (25.6, 11), (25.6, 15), (27.2, 15), (27.2, 20),
                   (29, 20), (29, 25), (31, 25), (31, 36)], ink)
        p.line([(22.8, 12.5), (22.8, 34)], paper.opacity(0.85), width: 0.75)
        p.line([(25.1, 16.9), (25.1, 34)], paper.opacity(0.65), width: 0.7)
        p.line([(20.2, 21.1), (20.2, 31.4)], paper.opacity(0.62), width: 0.7)
        p.polygon([(0, 38), (0, 28), (5, 28), (5, 31), (8, 31), (8, 25),
                   (13, 25), (13, 27), (16, 27), (16, 36), (29, 36), (29, 29),
                   (33, 29), (33, 25), (35, 25), (37, 20.5), (39.2, 25),
                   (40, 25), (40, 32), (44, 32), (44, 27), (46, 27), (46, 38)], ink)
        p.line([(36.8, 25.8), (36.8, 32.6)], paper.opacity(0.65), width: 0.75)
        p.line([(10.4, 28), (10.4, 32.7)], paper.opacity(0.65), width: 0.8)
        p.rectangle(0, 38, 46, 8, far)
        p.line([(0, 38), (46, 38)], glint, width: 0.85)
        for (x, y, w): (CGFloat, CGFloat, CGFloat) in [(2, 40, 11), (17, 40.8, 10), (32, 40, 10), (8, 43, 13), (28, 43, 8)] {
            p.line([(x, y), (x + w, y)], ink.opacity(0.61), width: 0.65)
        }
    }

    private func london(on p: PrintPlate) {
        let ink = Color(red: 0.399, green: 0.351, blue: 0.257)
        let shadow = Color(red: 0.684, green: 0.602, blue: 0.445)
        let ivory = Color(red: 0.977, green: 0.941, blue: 0.810)
        p.rectangle(0, 0, 46, 46, paper)
        p.circle(33.5, 12.5, radius: 6.3, ivory)
        p.line([(0, 14), (10, 14)], ivory, width: 0.8)
        p.line([(29, 22), (43, 22)], ivory, width: 0.7)
        p.polygon([(0, 35), (0, 27), (6, 27), (7, 23), (9, 27), (16, 27),
                   (16, 22), (23, 22), (23, 28), (29, 28), (29, 24), (32, 25),
                   (34, 21), (36, 25), (40, 25), (40, 28), (46, 28), (46, 35)], shadow)
        // Elizabeth Tower and the low roofline of the Palace of Westminster.
        p.rectangle(15, 17.8, 8.8, 17.7, ink)
        p.polygon([(14.1, 18.1), (15.4, 15.5), (15.9, 13.4), (17.5, 11),
                   (19.2, 5), (20.8, 11), (22.5, 13.4), (23, 15.5), (24.5, 18.1)], ink)
        p.line([(19.2, 4.2), (19.2, 7.5)], ink, width: 0.75)
        p.line([(16.7, 14.6), (21.9, 14.6)], ivory, width: 0.75)
        p.rectangle(14.3, 17.4, 10.3, 1, ivory)
        p.circle(19.4, 21.8, radius: 2.9, ivory)
        p.line([(19.6, 19.9), (19.6, 21.9), (21, 22.4)], ink, width: 0.8)
        p.line([(15.8, 25.9), (23.3, 25.9)], paper, width: 0.7)
        for x: CGFloat in [17, 19.5, 22] {
            p.line([(x, 27.3), (x, 33.6)], paper, width: 0.8)
        }
        p.polygon([(0, 38), (0, 33), (2, 33), (2, 30), (4, 28), (6, 30),
                   (6, 33), (9, 33), (9, 30.8), (13, 30.8), (13, 33),
                   (26, 33), (26, 30), (28, 28.3), (30, 30), (30, 32),
                   (33, 32), (33, 28.2), (35, 26.8), (37, 28.2), (37, 32),
                   (41, 32), (43, 29.6), (45, 32), (46, 32), (46, 38)], ink)
        for x: CGFloat in [4.3, 8.5, 11.5, 27.8, 31.2, 34.7, 38, 41.5] {
            p.line([(x, 34), (x, 36.1)], paper, width: 0.9)
        }
        p.rectangle(0, 38, 46, 8, shadow)
        p.line([(0, 38.4), (46, 38.4)], ivory, width: 0.85)
        for (x, y, w): (CGFloat, CGFloat, CGFloat) in [(0, 40.9, 8), (12, 40.5, 13), (29, 41, 12), (4, 43.5, 12), (21, 43, 9)] {
            p.line([(x, y), (x + w, y)], paper, width: 0.7)
        }
    }

    private func tokyo(on p: PrintPlate) {
        let rose = Color(red: 0.788, green: 0.481, blue: 0.406)
        let ink = Color(red: 0.422, green: 0.281, blue: 0.274)
        let ivory = Color(red: 0.981, green: 0.896, blue: 0.786)
        p.rectangle(0, 0, 46, 46, paper)
        p.circle(32.6, 12.4, radius: 6.4, rose)
        p.polygon([(0, 29), (5, 26), (9, 25.8), (15.3, 18.2), (17.5, 18.3),
                   (21, 23.4), (26, 26.2), (32, 28), (37, 26.8), (46, 30),
                   (46, 39), (0, 39)], rose.opacity(0.55))
        p.polygon([(11.3, 23), (15.3, 18.2), (17.5, 18.3), (20.9, 23.4), (17.8, 21.4),
                   (16.3, 22.1), (15, 20.5), (13.5, 22.7)], ivory)
        p.polygon([(0, 34), (6, 32.3), (10, 32.5), (17, 30.2), (25, 31), (33, 28.6),
                   (39, 29.7), (46, 27.7), (46, 39), (0, 39)], rose)
        p.rectangle(0, 35.8, 46, 10.2, paper)
        for (x, y, w): (CGFloat, CGFloat, CGFloat) in [(0, 38, 11), (17, 37.6, 9), (33, 38, 13), (5, 41, 12), (21, 41.6, 16), (0, 44, 9)] {
            p.line([(x, y), (x + w, y)], rose, width: 0.75)
        }
        // A torii's upward-swept cap and subtly splayed posts read at small sizes.
        var cap = Path()
        cap.move(to: CGPoint(x: 6, y: 12.5))
        cap.addQuadCurve(to: CGPoint(x: 37.5, y: 12.5), control: CGPoint(x: 22, y: 17))
        cap.addLine(to: CGPoint(x: 35.9, y: 15.65))
        cap.addQuadCurve(to: CGPoint(x: 7.5, y: 15.65), control: CGPoint(x: 22, y: 18.8))
        cap.closeSubpath()
        p.fill(cap, ink)
        p.polygon([(12.9, 16), (15.8, 16.2), (15, 37), (11.9, 37)], ink)
        p.polygon([(28.1, 16.2), (30.8, 16), (31.9, 37), (28.9, 37)], ink)
        p.rectangle(9.1, 21, 25.4, 2.5, ink)
        p.rectangle(20.7, 17.2, 2, 3.9, ink)
        p.line([(14.4, 25), (14.1, 35.3)], ivory.opacity(0.67), width: 0.65)
        p.line([(30.1, 25), (30.6, 35.3)], ivory.opacity(0.67), width: 0.65)
        p.rectangle(11.1, 36.3, 4.7, 1.2, ink)
        p.rectangle(28.5, 36.3, 4.4, 1.2, ink)
    }

    private func lagos(on p: PrintPlate) {
        let clay = Color(red: 0.746, green: 0.428, blue: 0.32)
        let ink = Color(red: 0.166, green: 0.328, blue: 0.318)
        let light = Color(red: 0.989, green: 0.914, blue: 0.737)
        p.rectangle(0, 0, 46, 46, paper)
        p.circle(11.4, 11.4, radius: 5.2, clay)
        p.line([(3.6, 16.1), (11.2, 16.1)], light, width: 0.65)
        p.polygon([(0, 26), (2, 26), (2, 23), (5.5, 23), (5.5, 24.7), (8, 24.7),
                   (8, 21), (9.5, 21), (9.5, 19.5), (12, 19.5), (12, 24.5), (15.4, 24.5),
                   (15.4, 22.8), (18.2, 22.8), (18.2, 25.4), (33, 25.4), (33, 22.2),
                   (36.2, 22.2), (36.2, 24.6), (39, 24.6), (39, 20.7), (42.5, 20.7),
                   (42.5, 23), (44.5, 23), (44.5, 25.4), (46, 25.4), (46, 33), (0, 33)],
                  clay.opacity(0.58))
        p.rectangle(0, 32, 46, 14, ink.opacity(0.37))
        p.line([(0, 32), (46, 32)], light, width: 0.65)
        // Cable pairs spread from the main pylon to the gently rising bridge deck.
        for index in 0..<5 {
            let step = CGFloat(index)
            let y = 7.3 + step * 2.25
            p.line([(25.7, y), (0.3 + step * 4.3, 29.9 - step * 0.18)], ink, width: 0.52)
            p.line([(26.1, y), (47.1 - step * 3.55, 28 + step * 0.15)], ink, width: 0.52)
        }
        p.polygon([(25.1, 5.1), (26.6, 5.1), (27, 16.7), (31.4, 33.7), (28.9, 33.7),
                   (25.9, 20.5), (23.1, 34.2), (20.9, 34.2), (24.9, 16.7)], ink)
        p.line([(25.8, 6.5), (25.8, 16.7), (22.1, 32.9)], light, width: 0.54)
        p.polygon([(0, 29.1), (46, 27.2), (46, 29.1), (0, 31.4)], ink)
        p.line([(0, 29.0), (46, 27.1)], light, width: 0.67)
        p.polygon([(3.2, 30.9), (4.8, 30.8), (4.5, 33.3), (3.1, 33.3)], ink)
        p.polygon([(41.7, 29.1), (43.0, 29.1), (43.4, 32.5), (41.9, 32.5)], ink)
        for (x, y, length): (CGFloat, CGFloat, CGFloat) in [
            (0.3, 35, 6), (10.7, 34.4, 7), (23, 35.6, 6.5), (37, 34.4, 6),
            (4, 38.5, 9), (17.5, 38, 4), (32, 38.3, 11), (0.6, 41.3, 6),
            (12, 42.7, 10), (27, 41.5, 9), (38, 44, 6)
        ] {
            p.line([(x, y), (x + length, y - 0.2)], light.opacity(0.88), width: 0.63)
        }
        // A small canoe gives the bridge scale and breaks up the waterline.
        p.polygon([(8, 36.4), (11.3, 37), (15.9, 36.4), (14.5, 37.8), (10.1, 38)], ink)
    }

    private func globe(on p: PrintPlate) {
        let ink = Color(red: 0.284, green: 0.419, blue: 0.361)
        let pale = Color(red: 0.90, green: 0.90, blue: 0.765)
        p.rectangle(0, 0, 46, 46, paper)
        p.circle(22, 20.6, radius: 11.3, pale)
        var grid = p.context
        grid.translateBy(x: 22, y: 20.6)
        grid.rotate(by: .degrees(-20))
        let ring = Path(ellipseIn: CGRect(x: -11.3, y: -11.3, width: 22.6, height: 22.6))
        grid.stroke(ring, with: .color(ink), lineWidth: 1.05)
        let meridian = Path(ellipseIn: CGRect(x: -5.3, y: -11.3, width: 10.6, height: 22.6))
        grid.stroke(meridian, with: .color(ink), lineWidth: 0.9)
        var bands = Path()
        for y: CGFloat in [-5, 0, 5] {
            let x = (11.3 * 11.3 - y * y).squareRoot()
            bands.move(to: CGPoint(x: -x, y: y))
            bands.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: 0, y: y + 2))
        }
        grid.stroke(bands, with: .color(ink), lineWidth: 0.8)
        var arc = Path()
        arc.addArc(center: CGPoint(x: 22, y: 20.6), radius: 14, startAngle: .degrees(-110), endAngle: .degrees(70), clockwise: false)
        p.ink(arc, ink, width: 1.6)
        p.line([(26.8, 34), (27.7, 37.5), (18, 37.5), (29.8, 37.5)], ink, width: 1.7)
        p.line([(6, 39.9), (39, 39.9)], ink.opacity(0.36), width: 0.75)
    }
}
