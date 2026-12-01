import SwiftUI

/// An Atlantic-facing engraving for the All cities cover.
struct AtlasGlobe: View {
    private static let ocean = Color(red: 0.14, green: 0.30, blue: 0.30)
    private static let land = Color(red: 0.62, green: 0.69, blue: 0.57)
    private static let linen = Color(red: 0.93, green: 0.88, blue: 0.72)
    private static let brass = Color(red: 0.90, green: 0.74, blue: 0.46)

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 120
            context.translateBy(x: size.width / 2, y: size.height / 2)
            context.scaleBy(x: scale, y: scale)
            context.rotate(by: .degrees(-13))

            let disc = Self.circle(radius: 48)
            context.fill(disc, with: .color(Self.ocean))
            var map = context
            map.clip(to: disc)
            map.stroke(Self.graticule, with: .color(Self.linen.opacity(0.45)), lineWidth: 0.5)
            map.fill(Self.continents, with: .color(Self.land))
            var landInk = map
            landInk.clip(to: Self.continents)
            landInk.stroke(Self.hatching, with: .color(Self.ocean.opacity(0.29)), lineWidth: 0.42)
            landInk.stroke(Self.graticule, with: .color(Self.ocean.opacity(0.58)), lineWidth: 0.5)
            map.stroke(Self.continents, with: .color(Self.linen.opacity(0.86)), lineWidth: 0.45)
            map.stroke(Self.equator, with: .color(Self.brass), style: StrokeStyle(lineWidth: 0.8, dash: [2, 1.4]))
            context.stroke(disc, with: .color(Self.linen), lineWidth: 0.85)
            context.stroke(Self.circle(radius: 52.5), with: .color(Self.brass.opacity(0.66)), lineWidth: 0.6)
            context.stroke(Self.ticks, with: .color(Self.brass.opacity(0.85)), lineWidth: 0.7)
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private static func circle(radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2))
    }

    // Orthographic projection, centered on the tropical Atlantic. On the far side,
    // coastlines follow the rim so a landmass can meet the edge of the engraving.
    private static func project(_ longitude: Double, _ latitude: Double) -> (point: CGPoint, visible: Bool) {
        let radians = Double.pi / 180
        let longitude = (longitude + 18) * radians
        let latitude = latitude * radians
        let tilt = 14 * radians
        let x = cos(latitude) * sin(longitude)
        let y = cos(tilt) * sin(latitude) - sin(tilt) * cos(latitude) * cos(longitude)
        let visible = sin(tilt) * sin(latitude) + cos(tilt) * cos(latitude) * cos(longitude) >= 0
        let radius = visible ? 48 : 48.4 / hypot(x, y)
        return (CGPoint(x: radius * x, y: -radius * y), visible)
    }

    private static func projectedLine(_ coordinates: [(Double, Double)], close: Bool = false) -> Path {
        var path = Path()
        var drawing = false
        for (longitude, latitude) in coordinates {
            let (point, visible) = project(longitude, latitude)
            if visible || close {
                if drawing { path.addLine(to: point) } else { path.move(to: point) }
            }
            drawing = close || visible
        }
        if close { path.closeSubpath() }
        return path
    }

    private static let graticule: Path = {
        var path = Path()
        for longitude in stride(from: -180, to: 180, by: 20) {
            path.addPath(projectedLine(stride(from: -90, through: 90, by: 2).map { (Double(longitude), Double($0)) }))
        }
        for latitude in stride(from: -80, through: 80, by: 20) where latitude != 0 {
            path.addPath(projectedLine(stride(from: -180, through: 180, by: 2).map { (Double($0), Double(latitude)) }))
        }
        return path
    }()

    private static let equator = projectedLine(stride(from: -180, through: 180, by: 2).map { (Double($0), 0) })

    private static let hatching: Path = {
        var path = Path()
        for y in stride(from: -65, through: 65, by: 2) {
            path.move(to: CGPoint(x: -50, y: y))
            path.addLine(to: CGPoint(x: 50, y: y + 16))
        }
        return path
    }()

    private static let ticks: Path = {
        var path = Path()
        for step in 0..<72 {
            let angle = Double(step) * .pi / 36
            let radius = step.isMultiple(of: 6) ? 55.4 : 51.4
            path.move(to: CGPoint(x: 50 * cos(angle), y: 50 * sin(angle)))
            path.addLine(to: CGPoint(x: radius * cos(angle), y: radius * sin(angle)))
        }
        return path
    }()

    private static let continents: Path = {
        // Simplified coasts retain the peninsulas and islands visible at stamp size.
        let coasts: [[(Double, Double)]] = [
            // Africa and Madagascar.
            [(-17,15),(-16,21),(-13,28),(-10,30),(-6,36),(0,36),(3,37),(10,37),(11,33),
             (16,31),(20,33),(25,32),(32,31),(35,25),(37,20),(42,13),(45,11),(51,12),
             (50,7),(44,1),(41,-2),(40,-10),(41,-15),(36,-20),(35,-24),(33,-26),
             (31,-30),(27,-33),(20,-35),(18,-34),(15,-28),(13,-24),(12,-17),(13,-12),
             (12,-6),(9,-2),(9,4),(6,4),(4,6),(0,6),(-5,5),(-8,4),(-13,8),(-16,12)],
            [(49,-12),(50,-16),(48,-23),(45,-26),(44,-23),(44,-19),(47,-16)],
            // Europe, western Asia and Arabia.
            [(-9,37),(-9,43),(-2,44),(-5,48),(-2,49),(1,51),(5,53),(8,54),(9,58),
             (11,57),(12,55),(14,54),(20,55),(23,60),(20,60),(17,57),(13,56),(11,59),
             (7,58),(5,61),(8,64),(12,67),(18,69),(26,71),(32,70),(33,68),(40,67),
             (40,69),(48,68),(55,71),(67,70),(74,73),(90,77),(110,74),(125,73),
             (145,71),(164,68),(170,60),(150,48),(130,38),(119,27),(112,22),(105,17),
             (108,12),(104,9),(101,13),(100,8),(103,2),(100,4),(96,16),(93,18),
             (90,22),(87,22),(80,15),(77,8),(74,14),(69,22),(66,25),(59,25),
             (56,27),(52,27),(49,30),(48,29),(50,25),(55,23),(57,24),(59,22),
             (57,18),(52,16),(45,13),(43,13),(39,20),(35,28),(33,31),(35,34),
             (36,36),(32,36),(29,37),(27,39),(26,41),(24,40),(23,37),(21,37),
             (20,40),(16,43),(14,45),(13,45),(14,42),(18,40),(16,39),(12,42),
             (10,44),(8,44),(6,43),(3,43),(2,41),(0,40),(-1,38),(-5,36)],
            [(-6,50),(-3,51),(-5,53),(-3,55),(-6,56),(-5,58),(-3,59),(-2,57),
             (-2,55),(0,53),(2,53),(1,51)],
            [(-10,52),(-10,54),(-8,55),(-6,55),(-6,53),(-8,52)],
            [(-24,64),(-22,66),(-17,66),(-13,65),(-16,64),(-20,63)],
            [(-54,60),(-58,65),(-54,70),(-58,75),(-66,77),(-63,81),(-45,83),
             (-26,82),(-20,78),(-18,74),(-22,70),(-31,68),(-40,65),(-44,61)],
            // The Americas.
            [(-147,60),(-140,69),(-123,72),(-103,73),(-95,70),(-94,66),(-88,68),
             (-86,65),(-92,62),(-94,57),(-86,55),(-82,55),(-81,59),(-78,62),
             (-77,57),(-70,59),(-65,60),(-62,56),(-57,52),(-65,50),(-68,48),
             (-65,48),(-59,46),(-64,44),(-67,45),(-70,43),(-74,41),(-75,38),
             (-76,35),(-80,32),(-80,26),(-82,25),(-83,29),(-88,30),(-90,29),
             (-95,29),(-97,26),(-98,22),(-96,19),(-92,18),(-90,21),(-87,21),
             (-88,16),(-84,16),(-83,14),(-83,10),(-80,9),(-78,9),(-77,8),
             (-80,7),(-84,9),(-88,13),(-92,15),(-97,16),(-105,20),(-110,23),
             (-114,29),(-117,32),(-123,38),(-124,45),(-127,50),(-135,57)],
            [(-79,9),(-75,11),(-72,12),(-70,11),(-63,11),(-60,9),(-54,6),(-51,4),
             (-50,1),(-47,0),(-41,-3),(-35,-5),(-35,-9),(-38,-13),(-39,-18),
             (-41,-22),(-46,-24),(-49,-28),(-52,-32),(-54,-34),(-58,-35),
             (-57,-38),(-62,-39),(-64,-42),(-66,-47),(-69,-51),(-66,-55),
             (-72,-54),(-75,-50),(-74,-44),(-72,-40),(-72,-34),(-71,-29),
             (-70,-18),(-75,-15),(-79,-9),(-81,-5),(-80,-2),(-81,1),(-78,4)],
            [(-85,22),(-82,23),(-79,22),(-75,20),(-79,21),(-82,22)]
        ]
        var path = Path()
        for coast in coasts { path.addPath(projectedLine(coast, close: true)) }
        return path
    }()
}
