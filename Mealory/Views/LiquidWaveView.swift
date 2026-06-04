import SwiftUI

struct LiquidWaveView: View {
    let progress: Double
    var tint: Color = .mealoryRed

    private var clampedProgress: CGFloat {
        CGFloat(min(max(progress, 0), 1))
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            GeometryReader { proxy in
                let time = timeline.date.timeIntervalSinceReferenceDate
                let phase = CGFloat(time.truncatingRemainder(dividingBy: 2.8) / 2.8) * .pi * 2
                let side = min(proxy.size.width, proxy.size.height)
                let amplitude = max(1.4, side * 0.035)

                ZStack {
                    WaveShape(
                        progress: clampedProgress,
                        phase: phase,
                        amplitude: amplitude
                    )
                    .fill(
                        LinearGradient(
                            colors: [
                                tint.opacity(0.94),
                                tint.opacity(0.82),
                                Color.mealoryRed.opacity(0.96)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    WaveShape(
                        progress: clampedProgress,
                        phase: phase + .pi,
                        amplitude: max(1, side * 0.025)
                    )
                    .fill(.white.opacity(0.12))
                    .blendMode(.screen)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

#if DEBUG
#Preview("Liquid Wave") {
    LiquidWaveView(progress: 0.60, tint: .mealoryRed)
        .clipShape(HeartShape())
        .frame(width: 220, height: 210)
        .padding(24)
        .background(MealoryBackground())
}
#endif
