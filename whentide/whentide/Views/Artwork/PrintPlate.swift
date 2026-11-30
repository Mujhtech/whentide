import SwiftUI

/// Small drawing primitives shared by the coastal illustration and the city miniatures.
struct PrintPlate {
    var context: GraphicsContext

    init(_ context: GraphicsContext, size: CGSize, designWidth: CGFloat, designHeight: CGFloat) {
        self.context = context
        self.context.scaleBy(x: size.width / designWidth, y: size.height / designHeight)
    }

    func fill(_ path: Path, _ color: Color) {
        context.fill(path, with: .color(color))
    }

    func ink(_ path: Path, _ color: Color, width: CGFloat = 0.7) {
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    func rectangle(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
        fill(Path(CGRect(x: x, y: y, width: w, height: h)), color)
    }

    func circle(_ x: CGFloat, _ y: CGFloat, radius: CGFloat, _ color: Color) {
        fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius)), color)
    }

    func polygon(_ points: [(CGFloat, CGFloat)], _ color: Color) {
        var path = Self.path(through: points)
        path.closeSubpath()
        fill(path, color)
    }

    func line(_ points: [(CGFloat, CGFloat)], _ color: Color, width: CGFloat = 0.7) {
        ink(Self.path(through: points), color, width: width)
    }

    private static func path(through points: [(CGFloat, CGFloat)]) -> Path {
        var path = Path()
        if let first = points.first {
            path.move(to: CGPoint(x: first.0, y: first.1))
            for point in points.dropFirst() {
                path.addLine(to: CGPoint(x: point.0, y: point.1))
            }
        }
        return path
    }
}
