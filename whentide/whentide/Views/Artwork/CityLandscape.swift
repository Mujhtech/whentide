import SwiftUI

/// Small imaginary travel prints for locations without a dedicated landmark illustration.
struct CityLandscape {
    private enum Scene {
        case rooftops, ridges, harbour, terraces, skyline

        init(identifier: String, variation: inout PrintVariation) {
            let neighbourhoods: [Scene] = [.rooftops, .terraces, .skyline]
            let neighbourhood = neighbourhoods[variation.index(neighbourhoods.count)]
            switch identifier.split(separator: "/").first {
            case "Antarctica", "Arctic":
                self = .ridges
            case "Pacific", "Indian", "Atlantic":
                self = .harbour
            default:
                switch identifier {
                case "America/Anchorage", "America/Argentina/Mendoza", "America/Boise",
                     "America/Denver", "America/La_Paz", "America/Santiago", "America/Whitehorse",
                     "Asia/Almaty", "Asia/Bishkek", "Asia/Dushanbe", "Asia/Kathmandu",
                     "Asia/Thimphu", "Asia/Yerevan", "Europe/Andorra", "Europe/Zurich":
                    self = .ridges
                case "Africa/Banjul", "Africa/Dakar", "Africa/Dar_es_Salaam",
                     "Africa/Maputo", "Africa/Mombasa", "America/Belize", "America/Halifax",
                     "America/Havana", "America/Vancouver", "Asia/Hong_Kong", "Asia/Manila",
                     "Asia/Singapore", "Australia/Hobart", "Australia/Perth", "Europe/Helsinki",
                     "Europe/Lisbon", "Europe/Malta", "Europe/Oslo", "Europe/Stockholm":
                    self = .harbour
                default:
                    self = neighbourhood
                }
            }
        }
    }

    private let scene: Scene
    private let colors: PrintColors
    private let variation: PrintVariation

    init(identifier: String) {
        var variation = PrintVariation(identifier)
        scene = Scene(identifier: identifier, variation: &variation)
        colors = PrintColors.editions[variation.index(PrintColors.editions.count)]
        self.variation = variation
    }

    var paper: Color { colors.paper }

    func draw(on p: PrintPlate) {
        var variation = variation
        p.rectangle(0, 0, 46, 46, paper)
        let sunX = variation.number(7...39)
        let sunY = variation.number(9...16)
        p.circle(sunX, sunY, radius: variation.number(4.5...6.7), colors.sun)
        let streak = sunX > 22 ? variation.number(2...10) : variation.number(25...32)
        p.line([(streak, sunY + 2), (streak + 9, sunY + 2)], colors.light, width: 0.8)
        p.line([(streak + 3, sunY + 4), (streak + 7, sunY + 4)], colors.light, width: 0.55)

        switch scene {
        case .rooftops: rooftops(on: p, variation: &variation)
        case .ridges: ridges(on: p, variation: &variation)
        case .harbour: harbour(on: p, variation: &variation)
        case .terraces: terraces(on: p, variation: &variation)
        case .skyline: skyline(on: p, variation: &variation)
        }
    }

    private func rooftops(on p: PrintPlate, variation: inout PrintVariation) {
        for row in 0..<2 {
            var x = -variation.number(1...6)
            while x < 46 {
                let width = variation.number(7...13)
                let eaves = variation.number(22...29) + CGFloat(row * 9)
                let peak = eaves - variation.number(3...7)
                let gable = x + width * variation.number(0.30...0.66)
                let wall = row == 0 ? colors.mid : colors.ink
                p.polygon([(x, 46), (x, eaves), (gable, peak), (x + width, eaves), (x + width, 46)], wall)
                p.rectangle(x + width * 0.66, peak, 1.15, eaves - peak, wall)
                p.line([(x + 0.6, eaves), (gable, peak + 0.5)], colors.light.opacity(0.82), width: 0.65)
                for window in 0..<2 {
                    let windowX = x + width * (0.24 + CGFloat(window) * 0.37)
                    p.rectangle(windowX, eaves + 2.2, 1.1, 2.5, colors.light.opacity(0.85))
                }
                x += width - 0.2
            }
        }
        p.line([(0, 44), (46, 44)], colors.mid.opacity(0.7), width: 0.65)
    }

    private func ridges(on p: PrintPlate, variation: inout PrintVariation) {
        let peak = variation.number(13...34)
        let tip = variation.number(10...17)
        p.polygon([(0, 25), (8, 19), (17, 24), (29, 15), (46, 26), (46, 46), (0, 46)], colors.mid.opacity(0.65))
        p.polygon([(0, 33), (peak - 8, tip + 8), (peak - 3, tip + 5), (peak, tip),
                   (peak + 8, tip + 8), (46, 30), (46, 46), (0, 46)], colors.ink)
        p.polygon([(peak, tip), (peak + 1, tip + 7), (peak - 1, tip + 8),
                   (peak + 4, tip + 14), (peak + 8, tip + 15), (peak + 8, tip + 8)], colors.mid)
        for index in 0..<3 {
            let offset = CGFloat(index) * 2.6
            p.line([(peak - 1 - offset, tip + 7 + offset), (peak - 6 - offset, tip + 13 + offset)],
                   paper.opacity(0.75), width: 0.57)
        }
        let valley = variation.number(10...32)
        p.polygon([(0, 31), (valley, 36), (36, 30), (46, 29), (46, 46), (0, 46)], colors.mid)
        p.polygon([(0, 37), (valley, 40), (39, 34), (46, 33), (46, 46), (0, 46)], colors.ink)
        p.line([(2, 39), (valley, 41), (35, 36.8)], colors.light.opacity(0.72), width: 0.68)
        p.line([(13, 45), (27, 41.7), (41, 39.2)], colors.mid, width: 0.65)
    }

    private func harbour(on p: PrintPlate, variation: inout PrintVariation) {
        let headland = variation.number(13...27)
        p.polygon([(0, 21), (7, 22), (headland - 4, 25), (headland, 28),
                   (34, 29.5), (46, 30.5), (46, 46), (0, 46)], colors.mid)
        p.polygon([(0, 25), (8, 26), (15, 29), (23, 30.2), (0, 32)], colors.ink)
        p.rectangle(0, 30.8, 46, 15.2, colors.mid)
        p.line([(0, 31.5), (46, 31.5)], colors.light, width: 0.65)
        for row in 0..<3 {
            let y = CGFloat(35 + row * 4)
            let start = variation.number(-6...2)
            for index in 0..<4 {
                let x = start + CGFloat(index) * 14
                p.line([(x, y), (x + variation.number(5...10), y - 0.2)], paper.opacity(0.85), width: 0.65)
            }
        }

        let mast = variation.number(19...34)
        let top = variation.number(16...21)
        p.line([(mast, top), (mast, 34.4)], colors.ink, width: 0.75)
        p.polygon([(mast - 0.8, top + 1.2), (mast - 0.8, 31.9), (mast - 8.8, 32.7)], colors.light)
        p.polygon([(mast + 1, top + 4), (mast + 6.7, 32.4), (mast + 1, 31.9)], colors.ink)
        p.polygon([(mast - 9, 33.6), (mast + 7.8, 33.1), (mast + 5.8, 35.5), (mast - 5.6, 36)], colors.ink)
        p.line([(mast - 5, 37.2), (mast + 3.2, 36.8)], colors.ink.opacity(0.55), width: 0.7)
    }

    private func terraces(on p: PrintPlate, variation: inout PrintVariation) {
        let fold = variation.number(13...34)
        p.polygon([(0, 24), (9, 21), (fold, 25), (37, 20), (46, 23), (46, 46), (0, 46)], colors.mid.opacity(0.72))
        p.polygon([(0, 26), (fold, 29), (46, 22), (46, 46), (0, 46)], colors.mid)
        p.polygon([(0, 28), (9, 29), (fold, 32), (46, 26), (46, 28.5), (fold, 35), (9, 31), (0, 30)], colors.light)
        p.polygon([(0, 33), (fold, 36.5), (46, 30), (46, 32), (fold, 39), (0, 35)], colors.ink)
        p.polygon([(0, 37), (fold, 40), (46, 34), (46, 46), (0, 46)], colors.ink)
        p.line([(0, 39), (fold, 42), (46, 36.5)], paper.opacity(0.8), width: 0.75)

        let grove = variation.number(8...33)
        for offset: CGFloat in [-3.5, 0, 3.2] {
            let x = grove + offset
            let base = 29 + offset * 0.12
            let top = base - variation.number(7...13)
            p.polygon([(x, top), (x + 1.5, top + 4), (x + 1.7, base - 2.2),
                       (x, base), (x - 1.5, base - 2), (x - 1.1, top + 3.8)], colors.ink)
            p.line([(x, base - 2), (x, base + 0.8)], colors.ink, width: 0.7)
        }
    }

    private func skyline(on p: PrintPlate, variation: inout PrintVariation) {
        for row in 0..<2 {
            var x = -variation.number(1...4)
            while x < 46 {
                let width = variation.number(4.5...8.5)
                let top = variation.number(13...26) + CGFloat(row * 8)
                let wall = row == 0 ? colors.mid : colors.ink
                p.rectangle(x + 0.3, top + 2, width - 0.6, 39 - top, wall)
                p.rectangle(x + 1.1, top, width - 2.2, 3, wall)
                p.line([(x + 1.3, top + 0.7), (x + width - 1.4, top + 0.7)], colors.light.opacity(0.85), width: 0.55)
                for window in 0..<2 {
                    let windowX = x + 1.4 + CGFloat(window) * 1.9
                    p.line([(windowX, top + 4), (windowX, top + 7)], paper.opacity(0.78), width: 0.62)
                }
                x += width
            }
        }
        p.rectangle(0, 38.5, 46, 7.5, colors.ink)
        p.line([(0, 39), (46, 39)], colors.light.opacity(0.8), width: 0.7)
        p.line([(3, 42), (17, 42), (23, 43)], colors.mid, width: 0.65)
        p.line([(29, 41), (43, 41)], colors.mid, width: 0.65)
    }
}

private struct PrintColors {
    let paper: Color
    let mid: Color
    let ink: Color
    let sun: Color
    let light = Color(red: 0.987, green: 0.946, blue: 0.808)

    init(_ paper: UInt32, _ mid: UInt32, _ ink: UInt32, _ sun: UInt32) {
        func pigment(_ rgb: UInt32) -> Color {
            Color(red: Double(rgb >> 16) / 255, green: Double((rgb >> 8) & 255) / 255, blue: Double(rgb & 255) / 255)
        }
        self.paper = pigment(paper)
        self.mid = pigment(mid)
        self.ink = pigment(ink)
        self.sun = pigment(sun)
    }

    static let editions = [
        PrintColors(0xCFDEE0, 0x84A6AF, 0x365B6B, 0xE4AA78),
        PrintColors(0xE7DCC1, 0xB9A472, 0x575338, 0xD89063),
        PrintColors(0xDDDFCB, 0x9CAC86, 0x385C50, 0xD39A70),
        PrintColors(0xEED4BE, 0xC58B77, 0x714F50, 0xD79966),
        PrintColors(0xDFD9E6, 0xA49CAF, 0x4E536F, 0xE6B392),
        PrintColors(0xD2E0D9, 0x86AFA5, 0x365F62, 0xDDA26C),
        PrintColors(0xEDDFC5, 0xC2A78B, 0x675B65, 0xBD8068)
    ]
}

/// Swift's Hasher is randomized per process. FNV-1a and SplitMix64 keep each print stable across launches.
private struct PrintVariation {
    private var state: UInt64

    init(_ identifier: String) {
        state = identifier.utf8.reduce(0xcbf29ce484222325) { ($0 ^ UInt64($1)) &* 0x100000001b3 }
    }

    mutating func index(_ count: Int) -> Int { Int(next() % UInt64(count)) }

    mutating func number(_ range: ClosedRange<CGFloat>) -> CGFloat {
        let unit = CGFloat(next() >> 11) / 9_007_199_254_740_992
        return range.lowerBound + unit * (range.upperBound - range.lowerBound)
    }

    private mutating func next() -> UInt64 {
        state &+= 0x9e3779b97f4a7c15
        var value = state
        value = (value ^ (value >> 30)) &* 0xbf58476d1ce4e5b9
        value = (value ^ (value >> 27)) &* 0x94d049bb133111eb
        return value ^ (value >> 31)
    }
}
