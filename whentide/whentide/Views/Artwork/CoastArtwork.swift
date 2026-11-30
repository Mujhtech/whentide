import SwiftUI

struct CoastArtwork: View {
    let daylight: Bool

    private let sky = Color(red: 0.075, green: 0.205, blue: 0.222)
    private let shore = Color(red: 0.105, green: 0.267, blue: 0.277)
    private let distance = Color(red: 0.294, green: 0.450, blue: 0.430)
    private let sage = Color(red: 0.557, green: 0.658, blue: 0.570)
    private let gold = Color(red: 0.935, green: 0.735, blue: 0.405)
    private let linen = Color(red: 0.942, green: 0.891, blue: 0.725)

    var body: some View {
        Canvas { context, size in
            let plate = PrintPlate(context, size: size, designWidth: 400, designHeight: 145)
            plate.rectangle(0, 0, 400, 145, sky)
            if daylight {
                drawSun(on: plate)
            } else {
                drawNight(on: plate)
            }
            drawHorizon(on: plate)
            drawWater(on: plate)
            drawCliff(on: plate)
            drawLight(on: plate)
            plate.fill(Self.paperFiber, linen.opacity(0.13))
        }
        .clipped()
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private func drawSun(on plate: PrintPlate) {
        let x: CGFloat = 289, y: CGFloat = 47
        for radius: CGFloat in [22, 25] {
            let ring = Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius))
            plate.ink(ring, gold.opacity(radius == 22 ? 0.30 : 0.16), width: 0.45)
        }
        plate.circle(x, y, radius: 18, gold)
        // Fine cross-grain across the lower part of the sun.
        for index in 0..<7 {
            let dy = 3 + CGFloat(index) * 2.1
            let halfWidth = (18 * 18 - dy * dy).squareRoot()
            plate.line([(x - halfWidth, y + dy), (x + halfWidth, y + dy)], sky.opacity(0.36), width: 0.55)
        }
        flights(on: plate)
    }

    private func drawNight(on plate: PrintPlate) {
        plate.circle(290, 47, radius: 16, gold)
        plate.circle(297.4, 41.6, radius: 15.5, sky)
        for (x, y, radius): (CGFloat, CGFloat, CGFloat) in [
            (222, 31, 0.75), (252, 49, 0.75), (275, 17, 0.9), (317, 50, 0.8),
            (343, 23, 1.25), (370, 37, 0.6), (382, 15, 0.8), (235, 65, 0.5),
            (316, 23, 0.55), (353, 42, 0.60), (397, 51, 0.8)
        ] {
            plate.circle(x, y, radius: radius, linen.opacity(0.77))
        }
        plate.line([(343, 20), (343, 26)], linen.opacity(0.58), width: 0.55)
        plate.line([(340, 23), (346, 23)], linen.opacity(0.58), width: 0.55)
    }

    private func flights(on plate: PrintPlate) {
        for (x, y, scale): (CGFloat, CGFloat, CGFloat) in [(313, 36, 1), (324, 30, 0.62), (314, 27, 0.47)] {
            var bird = Path()
            bird.move(to: CGPoint(x: x - 4 * scale, y: y - scale))
            bird.addQuadCurve(to: CGPoint(x: x, y: y + 1.3 * scale), control: CGPoint(x: x - scale, y: y - scale))
            bird.addQuadCurve(to: CGPoint(x: x + 4 * scale, y: y - 2 * scale), control: CGPoint(x: x + scale, y: y - 1.7 * scale))
            plate.ink(bird, linen.opacity(0.75), width: 0.7 * scale)
        }
    }

    private func drawHorizon(on plate: PrintPlate) {
        plate.polygon([(200, 94), (215, 91), (228, 88), (237, 87), (246, 83), (257, 84), (268, 79),
                       (277, 78), (288, 72), (300, 72.5), (310, 76), (320, 74), (339, 63),
                       (351, 66), (373, 55), (383, 56), (400, 50), (400, 99), (215, 99)], distance)
        plate.polygon([(229, 92), (254, 88), (274, 85), (286, 80), (302, 79), (314, 81),
                       (335, 73), (352, 75), (377, 63), (400, 65), (400, 100), (229, 98)], shore)
        plate.line([(237, 89), (259, 84), (271, 82), (281, 78)], sage.opacity(0.45), width: 0.6)
        plate.line([(281, 83), (294, 78), (304, 77)], sage.opacity(0.43), width: 0.6)
        plate.line([(315, 78), (328, 74), (337, 69)], sage.opacity(0.4), width: 0.6)
        plate.rectangle(0, 94, 400, 51, shore)
        plate.line([(188, 94), (268, 94), (296, 93.3), (331, 94)], sage.opacity(0.72), width: 0.8)
    }

    private func drawWater(on plate: PrintPlate) {
        // Interrupted parallel swells turn into tighter strokes near the horizon.
        for row in 0..<12 {
            let depth = CGFloat(row) / 11
            let y = 96 + depth * depth * 51
            let period = 13 + 13 * depth
            var x = -45 + CGFloat((row * 17) % 35)
            var segment = 0
            while x < 404 {
                let span = CGFloat(12 + (row * 9 + segment * 13) % 29) + 8 * depth
                let opacity = x < 182 ? 0.105 : (x < 217 ? 0.18 : 0.41)
                var ripple = Path()
                for step in 0...10 {
                    let pointX = x + span * CGFloat(step) / 10
                    let offset = sin(pointX / period + CGFloat(row) * 0.63) * (0.4 + depth * 2.3)
                    let point = CGPoint(x: pointX, y: y + offset)
                    if step == 0 { ripple.move(to: point) } else { ripple.addLine(to: point) }
                }
                plate.ink(ripple, sage.opacity(opacity), width: 0.5 + 0.35 * depth)
                x += span + CGFloat(3 + (segment * 7 + row * 5) % 19)
                segment += 1
            }
        }
        // Small glints reflect the disk low in the water.
        for (x, y, length): (CGFloat, CGFloat, CGFloat) in [
            (281, 96, 12), (274, 98, 21), (285, 101, 14), (268, 104, 16),
            (276, 107, 18), (259, 112, 12), (280, 115, 11), (268, 119, 16)
        ] {
            plate.line([(x, y), (x + length, y - 0.25)], gold.opacity(0.55), width: 0.75)
        }
    }

    private func drawCliff(on plate: PrintPlate) {
        let crest: [(CGFloat, CGFloat)] = [
            (240, 145), (249, 140), (258, 139), (265, 134), (277, 133), (283, 129),
            (287, 122), (296, 117), (300, 111), (307, 108), (310, 104), (319, 102),
            (325, 97), (333, 96), (341, 92), (355, 91), (367, 87), (380, 88),
            (391, 82), (400, 80)
        ]
        plate.polygon(crest + [(400, 145)], sage)
        plate.polygon([(250, 145), (266, 139), (279, 137), (289, 130), (295, 123),
                       (304, 121), (309, 114), (320, 112), (324, 106), (334, 104),
                       (340, 101), (352, 101), (363, 96), (379, 95), (391, 88),
                       (400, 88), (400, 145)], sky)
        plate.line(crest, linen.opacity(0.78), width: 0.8)
        // Cut-rock strata follow the slope in staggered bands.
        for band in 0..<7 {
            let drop = CGFloat(band) * 5
            let shift = CGFloat((band * 9) % 13)
            plate.line([(286 + shift, 138 + drop), (302 + shift, 132 + drop),
                        (312 + shift, 124 + drop), (328 + shift, 119 + drop)],
                       sage.opacity(0.65), width: 0.8)
            plate.line([(332 + shift, 116 + drop), (341 + shift, 110 + drop),
                        (358 + shift, 108 + drop), (366 + shift, 104 + drop),
                        (384 + shift, 102 + drop), (402, 96 + drop)],
                       sage.opacity(0.54), width: 0.8)
        }
        for index in 0..<13 {
            let x = 320 + CGFloat(index) * 6.4
            let y = 104 - CGFloat(index) * 1.33
            plate.line([(x, y + 0.6), (x + 4.7, y - 2.1)], shore.opacity(0.85), width: 0.65)
        }
    }

    private func drawLight(on plate: PrintPlate) {
        // Lantern, gallery, tapered striped tower, and keeper's cottage.
        let ink = sky
        if !daylight {
            plate.polygon([(351, 63), (397, 54), (400, 62)], gold.opacity(0.11))
        }
        plate.polygon([(345, 92), (348, 67), (354, 67), (357, 92)], linen)
        plate.polygon([(352, 67), (354, 67), (357, 92), (353, 92)], sage)
        plate.polygon([(347, 74), (355, 74), (355.8, 80), (346.3, 80)], shore)
        plate.rectangle(345, 66, 12, 1.8, linen)
        plate.rectangle(347, 61.5, 8, 4.6, ink)
        plate.rectangle(348.2, 62, 2.4, 3.4, gold)
        plate.rectangle(351.6, 62, 2.1, 3.4, gold)
        plate.polygon([(345.7, 61.6), (350.7, 57.4), (351.6, 57.4), (356.1, 61.6)], linen)
        plate.line([(351, 56), (351, 57.8)], linen, width: 0.8)
        plate.rectangle(350, 84, 1.7, 3, ink)
        plate.rectangle(349, 89, 2.7, 3.6, ink)
        plate.polygon([(358, 85), (368, 85), (368, 90), (358, 91)], linen)
        plate.polygon([(357, 85.5), (360, 81.6), (366, 81.6), (369.5, 85.5)], shore)
        plate.rectangle(360, 86.8, 1.8, 2, ink)
        plate.rectangle(364, 86.8, 1.8, 2, ink)
    }

    private static let paperFiber: Path = {
        var fiber = Path()
        var state: UInt32 = 1891
        func unit() -> CGFloat {
            state = state &* 1664525 &+ 1013904223
            return CGFloat(state) / CGFloat(UInt32.max)
        }
        for _ in 0..<1300 {
            fiber.addRect(CGRect(x: unit() * 400, y: unit() * 145, width: 0.22 + unit() * 0.5, height: 0.35))
        }
        return fiber
    }()
}
