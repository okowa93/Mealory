import SwiftUI

struct LiquidHeartProgressView: View {
    let progress: Double
    let title: String
    var progressText: String?
    var tint: Color = .mealoryRed
    var showsText: Bool = true

    private var clampedProgress: CGFloat {
        CGFloat(min(max(progress, 0), 1))
    }

    private var displayProgressText: String {
        progressText ?? "\(Int((Double(clampedProgress) * 100).rounded()))%"
    }

    var body: some View {
        GeometryReader { proxy in
            let side = max(1, min(proxy.size.width, proxy.size.height))

            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate
                let animatedPhase = CGFloat(time.truncatingRemainder(dividingBy: 2.8) / 2.8) * .pi * 2

                ZStack {
                    HeartShape()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.95),
                                    Color.white.opacity(0.46)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .background {
                            HeartShape()
                                .fill(.ultraThinMaterial)
                        }
                        .overlay {
                            HeartShape()
                                .stroke(Color.white.opacity(0.95), lineWidth: max(1, side * 0.022))
                        }
                        .overlay {
                            HeartShape()
                                .stroke(Color.black.opacity(0.08), lineWidth: max(0.5, side * 0.004))
                        }
                        .shadow(
                            color: clampedProgress >= 1 ? tint.opacity(0.36) : Color.black.opacity(0.14),
                            radius: side * (clampedProgress >= 1 ? 0.13 : 0.07),
                            x: 0,
                            y: side * 0.04
                        )

                    liquidLayer(side: side, phase: animatedPhase)
                        .frame(width: side, height: side)
                        .clipShape(HeartShape())
                        .allowsHitTesting(false)

                    HeartShape()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.98),
                                    Color.white.opacity(0.62),
                                    Color.black.opacity(0.12),
                                    Color.white.opacity(0.82)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: max(1.4, side * 0.016)
                        )

                    if showsText {
                        textLayer(side: side)
                    }

                    HeartShape()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.34),
                                    Color.white.opacity(0.08),
                                    Color.clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .center
                            )
                        )
                        .blendMode(.screen)
                        .allowsHitTesting(false)
                }
                .frame(width: side, height: side)
                .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title) \(displayProgressText)")
    }

    private func liquidLayer(side: CGFloat, phase: CGFloat) -> some View {
        ZStack {
            WaveShape(
                progress: clampedProgress,
                phase: phase,
                amplitude: max(1.4, side * 0.035)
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
            .fill(Color.white.opacity(0.12))
            .blendMode(.screen)
        }
    }

    private func textLayer(side: CGFloat) -> some View {
        VStack(spacing: max(2, side * 0.018)) {
            Text(displayProgressText)
                .font(.system(size: side * 0.19, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.62)
                .shadow(color: .black.opacity(0.20), radius: side * 0.018, x: 0, y: side * 0.008)

            if !title.isEmpty {
                Text(title)
                    .font(.system(size: side * 0.068, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.94))
                    .lineLimit(1)
                    .minimumScaleFactor(0.58)
                    .shadow(color: .black.opacity(0.16), radius: side * 0.014, x: 0, y: side * 0.006)
            }
        }
        .frame(width: side * 0.64)
        .offset(y: side * 0.08)
        .allowsHitTesting(false)
    }
}

struct WaveShape: Shape {
    var progress: CGFloat
    var phase: CGFloat
    var amplitude: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(progress, phase) }
        set {
            progress = newValue.first
            phase = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let progress = min(max(progress, 0), 1)
        let baseY = rect.minY + rect.height * (1 - progress)
        let wavelength = max(1, rect.width * 0.9)
        let step = max(1, rect.width / 120)

        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: baseY))

        var x = rect.minX
        while x <= rect.maxX {
            let relativeX = (x - rect.minX) / wavelength
            let primary = sin(relativeX * .pi * 2 + phase) * amplitude
            let secondary = sin(relativeX * .pi * 4 + phase * 0.72) * amplitude * 0.22
            path.addLine(to: CGPoint(x: x, y: baseY + primary + secondary))
            x += step
        }

        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#if DEBUG
#Preview("Liquid Heart 60%") {
    LiquidHeartProgressView(
        progress: 0.60,
        title: "よく行く",
        tint: .mealoryRed
    )
    .frame(width: 230, height: 230)
    .padding(24)
    .background(MealoryBackground())
}

#Preview("Liquid Heart Icon") {
    LiquidHeartProgressView(
        progress: 0.60,
        title: "",
        tint: .mealoryRed,
        showsText: false
    )
    .frame(width: 44, height: 44)
    .padding(24)
    .background(MealoryBackground())
}
#endif
