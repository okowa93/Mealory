import SwiftUI

struct ShopHeartProgressView: View {
    let progress: Double
    let progressText: String
    let statusText: String
    let visitCountText: String
    let milestoneText: String
    var tint: Color = .mealoryRed

    private var clampedProgress: CGFloat {
        CGFloat(min(max(progress, 0), 1))
    }

    private var currentStepIndex: Int {
        ShopMemoryStatus.allCases.firstIndex { $0.rawValue == statusText } ?? 0
    }

    var body: some View {
        VStack(spacing: 16) {
            LiquidHeartProgressView(
                progress: Double(clampedProgress),
                title: statusText,
                progressText: progressText,
                tint: tint
            )
            .frame(width: 222, height: 222)

            VisitProgressStepView(
                currentStepIndex: currentStepIndex,
                tint: tint
            )
            .frame(maxWidth: .infinity)

            VStack(spacing: 8) {
                HStack(spacing: 10) {
                    Text(visitCountText)
                    Text(milestoneText)
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.mealoryInk.opacity(0.66))

                Text(statusText)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(tint)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(tint.opacity(0.10), in: Capsule())
            }
        }
    }
}

struct VisitProgressStepView: View {
    let currentStepIndex: Int
    var tint: Color = .mealoryRed

    private let steps = ShopMemoryStatus.allCases.map(\.rawValue)

    private var clampedStepIndex: Int {
        min(max(currentStepIndex, 0), steps.count - 1)
    }

    var body: some View {
        GeometryReader { proxy in
            let itemWidth = proxy.size.width / CGFloat(steps.count)

            ZStack(alignment: .topLeading) {
                ForEach(0..<(steps.count - 1), id: \.self) { index in
                    let startX = itemWidth * CGFloat(index) + itemWidth / 2 + 18
                    let lineWidth = max(12, itemWidth - 36)

                    Capsule()
                        .fill(Color.gray.opacity(0.18))
                        .frame(width: lineWidth, height: 3)
                        .position(x: startX + lineWidth / 2, y: 14)
                }

                HStack(alignment: .top, spacing: 0) {
                    ForEach(steps.indices, id: \.self) { index in
                        stepItem(index: index)
                            .frame(width: itemWidth)
                    }
                }
            }
        }
        .frame(height: 60)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 2)
        .padding(.top, 2)
        .padding(.bottom, 4)
    }

    private func stepItem(index: Int) -> some View {
        let isReached = index <= clampedStepIndex

        return VStack(spacing: 8) {
            Image(systemName: isReached ? "heart.fill" : "heart")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(isReached ? tint : Color.gray.opacity(0.38))
                .frame(width: 30, height: 30)

            Text(steps[index])
                .font(.system(size: 11.5, weight: .bold, design: .rounded))
                .foregroundStyle(isReached ? Color.mealoryInk.opacity(0.64) : Color.gray.opacity(0.62))
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .frame(maxWidth: .infinity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(steps[index]) \(isReached ? "達成" : "未達成")")
    }
}

#if DEBUG
#Preview("Shop Heart") {
    ShopHeartProgressView(
        progress: 0.60,
        progressText: "60%",
        statusText: "よく行く",
        visitCountText: "2回訪問",
        milestoneText: "あと1回で定番",
        tint: .mealoryRed
    )
    .padding(24)
    .background(MealoryBackground())
}
#endif
