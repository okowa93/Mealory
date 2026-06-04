import SwiftUI

struct ShopMemoryCardView: View {
    let presentation: ShopMemoryCardPresentation

    var body: some View {
        HStack(spacing: 16) {
            RoundedPhotoView(
                data: presentation.photoData,
                width: 88,
                height: 84,
                cornerRadius: 16
            )

            VStack(alignment: .leading, spacing: 10) {
                Text(presentation.name)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.mealoryInk)
                    .lineLimit(1)

                HStack(spacing: 10) {
                    Label(presentation.visitCountText, systemImage: "clock")
                    Label(presentation.latestVisitText, systemImage: "calendar")
                }
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(.black.opacity(0.42))
                .lineLimit(1)

                HStack(spacing: 8) {
                    HeartIconView(
                        progress: presentation.progress,
                        size: 30,
                        tint: presentation.theme.color,
                        outlineColor: Color.black.opacity(0.18),
                        weight: .regular
                    )

                    Text(presentation.progressText)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(presentation.theme.color)

                    if presentation.isMemorable {
                        Image(systemName: "sparkle")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(presentation.theme.color.opacity(0.86))
                    }
                }

                Text(presentation.statusText)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(presentation.theme.color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(presentation.theme.color.opacity(0.11), in: Capsule())
            }

            Spacer(minLength: 10)

            Image(systemName: "chevron.right")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.black.opacity(0.34))
        }
        .padding(13)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.white.opacity(0.70))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(.white.opacity(0.82), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.06), radius: 18, x: 0, y: 10)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview("Shop Memory Card") {
    ShopMemoryCardView(
        presentation: ShopMemoryCardPresentation(
            id: UUID(),
            name: "カフェ・ミモザ",
            photoData: nil,
            visitCountText: "4回訪問",
            latestVisitText: "2026.05.27",
            progress: 1.0,
            progressText: "100%",
            statusText: "思い出の場所",
            isMemorable: true,
            theme: .red
        )
    )
    .padding(24)
    .background(MealoryBackground())
}
#endif
