import SwiftUI

struct HeartShape: Shape {
    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let centerX = rect.midX
        let centerY = rect.midY
        let scale = side / 100

        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(
                x: centerX + (x - 50) * scale,
                y: centerY + (y - 50) * scale
            )
        }

        var path = Path()
        path.move(to: point(50, 86))

        path.addCurve(
            to: point(8, 38),
            control1: point(28, 70),
            control2: point(8, 58)
        )
        path.addCurve(
            to: point(35, 16),
            control1: point(8, 22),
            control2: point(23, 10)
        )
        path.addCurve(
            to: point(50, 25),
            control1: point(42, 16),
            control2: point(47, 20)
        )
        path.addCurve(
            to: point(65, 16),
            control1: point(53, 20),
            control2: point(58, 16)
        )
        path.addCurve(
            to: point(92, 38),
            control1: point(77, 10),
            control2: point(92, 22)
        )
        path.addCurve(
            to: point(50, 86),
            control1: point(92, 58),
            control2: point(72, 70)
        )

        path.closeSubpath()
        return path
    }
}

#if DEBUG
#Preview("Heart Shape") {
    HeartShape()
        .fill(Color.mealoryRed.opacity(0.82))
        .frame(width: 220, height: 220)
        .padding(24)
        .background(MealoryBackground())
}
#endif
