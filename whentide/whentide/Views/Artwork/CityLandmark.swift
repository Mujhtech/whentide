import SwiftUI

enum CityLandmark: String {
    case losAngeles = "America/Los_Angeles"
    case paris = "Europe/Paris"
    case sydney = "Australia/Sydney"
    case dubai = "Asia/Dubai"

    var paper: Color {
        switch self {
        case .losAngeles: Color(red: 0.97, green: 0.80, blue: 0.65)
        case .paris: Color(red: 0.88, green: 0.83, blue: 0.85)
        case .sydney: Color(red: 0.72, green: 0.83, blue: 0.85)
        case .dubai: Color(red: 0.92, green: 0.83, blue: 0.66)
        }
    }

    func draw(on plate: PrintPlate) {
        plate.rectangle(0, 0, 46, 46, paper)
        switch self {
        case .losAngeles: drawGriffith(on: plate)
        case .paris: drawEiffelTower(on: plate)
        case .sydney: drawOperaHouse(on: plate)
        case .dubai: drawBurjAlArab(on: plate)
        }
    }

    private func drawGriffith(on p: PrintPlate) {
        let sand = Color(red: 0.96, green: 0.88, blue: 0.69)
        let clay = Color(red: 0.80, green: 0.56, blue: 0.44)
        let olive = Color(red: 0.33, green: 0.42, blue: 0.33)
        let ink = Color(red: 0.20, green: 0.31, blue: 0.27)

        p.circle(34, 10, radius: 5.7, sand)
        p.line([(3, 12), (11, 12)], sand)
        p.polygon([(0, 25), (8, 19), (15, 21), (20, 18), (25, 19), (32, 16),
                   (37, 18), (42, 17), (46, 19), (46, 46), (0, 46)], clay)
        p.polygon([(0, 34), (11, 28), (18, 29), (27, 25), (35, 27), (46, 24),
                   (46, 46), (0, 46)], olive)

        // Griffith Observatory's copper domes step down from the central rotunda.
        p.rectangle(11, 27, 30, 6, sand)
        p.rectangle(20, 22.4, 13, 10, sand)
        for (x, y, r): (CGFloat, CGFloat, CGFloat) in [(26.5, 22.4, 6.1), (15, 27, 3.5), (37, 27, 3.5)] {
            var dome = Path()
            dome.addArc(center: CGPoint(x: x, y: y), radius: r, startAngle: .degrees(180),
                        endAngle: .degrees(360), clockwise: false)
            dome.closeSubpath()
            p.fill(dome, ink)
            p.line([(x - r, y + 0.6), (x + r, y + 0.6)], olive, width: 0.8)
            p.line([(x, y - r - 1.2), (x, y - r + 0.3)], ink, width: 0.6)
        }
        p.rectangle(23, 27.6, 7, 4.9, olive)
        for x: CGFloat in [23.4, 26.4, 29.1] { p.rectangle(x, 27.2, 0.8, 5.1, sand) }
        p.line([(20.7, 25.1), (32, 25.1)], clay)
        p.polygon([(0, 35), (8, 34), (14, 31.5), (21, 32.3), (32, 32.3), (41, 30.9),
                   (46, 33), (46, 46), (0, 46)], ink)
        p.line([(6, 38.5), (16, 35.3), (25, 35.7), (35, 34.4)], olive, width: 0.8)
        p.line([(22, 40), (30, 38.5), (42, 37.4)], olive, width: 0.6)

        // A fan palm frames the hillside.
        p.polygon([(5.1, 36), (6.7, 18), (7.8, 14), (7.9, 21), (6.6, 36)], ink)
        for (tipX, tipY, controlX, controlY): (CGFloat, CGFloat, CGFloat, CGFloat) in [
            (-1, 18, 2.3, 12), (0.5, 12.5, 2.5, 9.3), (4.6, 8.2, 7, 8.5),
            (11.3, 8.4, 8.3, 8.4), (15.4, 12.5, 12.7, 9.3), (14.5, 17.4, 13.7, 12.4)
        ] {
            var leaf = Path()
            leaf.move(to: CGPoint(x: 7.7, y: 14.5))
            leaf.addQuadCurve(to: CGPoint(x: tipX, y: tipY), control: CGPoint(x: controlX, y: controlY))
            leaf.addQuadCurve(to: CGPoint(x: 7.7, y: 15.1), control: CGPoint(x: controlX, y: controlY + 2.6))
            leaf.closeSubpath()
            p.fill(leaf, ink)
        }
    }

    private func drawEiffelTower(on p: PrintPlate) {
        let ink = Color(red: 0.29, green: 0.30, blue: 0.38)
        let rooftops = Color(red: 0.61, green: 0.54, blue: 0.59)
        let ivory = Color(red: 0.98, green: 0.90, blue: 0.75)
        p.circle(11, 11, radius: 5.3, ivory)
        p.polygon([(0, 28), (4, 25.5), (7, 25.5), (10, 28), (14, 27), (16, 29),
                   (32, 28), (35, 25), (39, 25), (42, 28), (46, 26), (46, 37), (0, 37)], rooftops)
        p.rectangle(0, 36.5, 46, 9.5, rooftops.opacity(0.6))
        // The open arch and flared feet keep the ironwork legible at small sizes.
        var tower = Path()
        tower.move(to: CGPoint(x: 23.4, y: 6))
        tower.addQuadCurve(to: CGPoint(x: 20.3, y: 23.5), control: CGPoint(x: 22.7, y: 17))
        tower.addQuadCurve(to: CGPoint(x: 12.8, y: 35.4), control: CGPoint(x: 17.5, y: 31))
        tower.addLine(to: CGPoint(x: 17.3, y: 35.4))
        tower.addQuadCurve(to: CGPoint(x: 23.7, y: 29.5), control: CGPoint(x: 19.9, y: 29.5))
        tower.addQuadCurve(to: CGPoint(x: 30.1, y: 35.4), control: CGPoint(x: 27.7, y: 29.5))
        tower.addLine(to: CGPoint(x: 34.6, y: 35.4))
        tower.addQuadCurve(to: CGPoint(x: 27.1, y: 23.5), control: CGPoint(x: 29.9, y: 31))
        tower.addQuadCurve(to: CGPoint(x: 24, y: 6), control: CGPoint(x: 24.7, y: 17))
        tower.closeSubpath()
        p.fill(tower, ink)
        p.line([(23.7, 4), (23.7, 7)], ink, width: 0.7)
        p.line([(22, 9.3), (25.3, 9.3)], ink, width: 0.75)
        p.polygon([(23.7, 16.5), (22, 22.8), (25.4, 22.8)], paper)
        p.polygon([(21.6, 24.6), (19.7, 27.7), (23.1, 27.7)], paper)
        p.polygon([(25.8, 24.6), (27.7, 27.7), (24.3, 27.7)], paper)
        p.line([(19.4, 23.7), (28, 23.7)], ink, width: 1.1)
        p.line([(16.9, 29), (30.5, 29)], ink, width: 1.3)
        p.line([(0, 35.6), (46, 35.6)], ink, width: 1.3)
        p.line([(3, 40.4), (13, 40.4)], ivory)
        p.line([(18, 39.1), (30, 39.1)], ivory)
        p.line([(32, 42), (43, 42)], ivory)
        p.line([(9, 43.2), (20, 43.2)], ivory.opacity(0.65))
    }

    private func drawOperaHouse(on p: PrintPlate) {
        let ink = Color(red: 0.19, green: 0.33, blue: 0.40)
        let water = Color(red: 0.39, green: 0.57, blue: 0.62)
        let shell = Color(red: 0.99, green: 0.93, blue: 0.78)
        let shadow = Color(red: 0.68, green: 0.68, blue: 0.58)
        p.circle(36, 9.8, radius: 5, shell)
        p.polygon([(0, 25.7), (7, 24.4), (13, 25.7), (18, 24.8), (25, 26),
                   (35, 24.1), (42, 25.2), (46, 24), (46, 32), (0, 32)], water.opacity(0.64))
        p.rectangle(0, 31, 46, 15, water)
        p.line([(0, 31.2), (46, 31.2)], shell, width: 0.7)
        p.polygon([(2, 31.3), (6, 28.2), (40, 28.2), (44, 30.6), (41, 33.1), (6, 33.1)], ink)
        // Each shell has a light tile face and a triangular recess under its lip.
        for (foot, peak, heel, peakY): (CGFloat, CGFloat, CGFloat, CGFloat) in [
            (9, 3.8, 17, 15.5), (14, 10, 24.3, 9), (21.4, 23.8, 32.5, 13), (29.5, 40.7, 39, 18.8)
        ] {
            var sail = Path()
            sail.move(to: CGPoint(x: foot, y: 28.8))
            sail.addQuadCurve(to: CGPoint(x: peak, y: peakY),
                              control: CGPoint(x: (foot + peak) / 2, y: peakY + 5))
            sail.addQuadCurve(to: CGPoint(x: heel, y: 28.8),
                              control: CGPoint(x: heel, y: peakY + 3))
            sail.closeSubpath()
            p.fill(sail, shell)
            p.polygon([(foot, 28.8), (peak + 1.2, peakY + 3.3), (heel, 28.8)], shadow)
            p.line([(foot, 28.8), (peak, peakY)], shell, width: 0.65)
        }
        p.line([(5, 30.6), (38, 30.6)], shadow, width: 0.6)
        p.line([(2, 36.1), (11, 36.1)], shell)
        p.line([(14, 38), (25, 38)], ink.opacity(0.62))
        p.line([(30, 35.6), (42, 35.6)], shell)
        p.line([(1, 41.5), (8, 41.5)], ink.opacity(0.62))
        p.line([(22, 42.5), (34, 42.5)], shell)
    }

    private func drawBurjAlArab(on p: PrintPlate) {
        let ink = Color(red: 0.22, green: 0.39, blue: 0.41)
        let sea = Color(red: 0.45, green: 0.65, blue: 0.64)
        let ivory = Color(red: 0.99, green: 0.96, blue: 0.83)
        p.circle(11, 11.5, radius: 5.6, ivory)
        p.rectangle(0, 32, 46, 14, sea)
        p.line([(0, 32), (46, 32)], ivory, width: 0.7)

        // The bow-shaped facade joins the straight mast at its upper and lower ends.
        var facade = Path()
        facade.move(to: CGPoint(x: 26.4, y: 8))
        facade.addQuadCurve(to: CGPoint(x: 13.5, y: 32.7), control: CGPoint(x: 13.9, y: 16))
        facade.addLine(to: CGPoint(x: 31.9, y: 32.7))
        facade.closeSubpath()
        p.fill(facade, ivory)
        var bow = Path()
        bow.move(to: CGPoint(x: 26.4, y: 8))
        bow.addQuadCurve(to: CGPoint(x: 13.5, y: 32.7), control: CGPoint(x: 13.9, y: 16))
        p.ink(bow, ink, width: 1.3)
        p.polygon([(26.2, 7), (27.8, 12.2), (34.3, 32.9), (31, 32.9)], ink)
        p.line([(25.9, 4.7), (26.8, 10)], ink, width: 0.7)
        for (x, y, endX): (CGFloat, CGFloat, CGFloat) in [
            (23.5, 13.3, 26.6), (20.8, 16.4, 27.2), (18.7, 19.5, 28.1),
            (17.1, 22.7, 28.6), (16.1, 25.8, 29.1), (15.4, 28.9, 29.8)
        ] { p.line([(x, y), (endX, y + 0.5)], sea, width: 0.72) }
        p.polygon([(20.5, 15.3), (16.4, 14.8), (16.4, 13.8), (22.1, 13.9)], ink)
        p.polygon([(7, 34), (12, 32), (35, 32), (40, 34), (35, 35.1), (11, 35.1)], ink)
        for (x, y, width): (CGFloat, CGFloat, CGFloat) in [(1, 36.6, 7), (12, 38.5, 10),
                                                           (27, 37.5, 11), (3, 42, 10), (21, 43, 9), (37, 41, 7)] {
            p.line([(x, y), (x + width, y)], ivory, width: 0.7)
        }
    }
}
