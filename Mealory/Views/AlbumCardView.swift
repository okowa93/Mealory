import SwiftUI

struct AlbumCardView: View {
    let presentation: AlbumCardPresentation

    var body: some View {
        HStack(spacing: 16) {
            CircularImageView(
                data: presentation.iconData,
                size: 64,
                symbolName: "person.2.fill",
                tint: presentation.theme.color
            )

            VStack(alignment: .leading, spacing: 10) {
                Text(presentation.name)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.mealoryInk)
                    .lineLimit(1)

                HStack(spacing: 10) {
                    Label(presentation.memoryCountText, systemImage: "photo.on.rectangle")
                    Label(presentation.latestShopText, systemImage: "fork.knife")
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.black.opacity(0.48))
                .lineLimit(1)

                HStack(spacing: 8) {
                    HeartIconView(
                        progress: presentation.heartProgress,
                        size: 22,
                        tint: presentation.theme.color,
                        outlineColor: Color.black.opacity(0.18),
                        weight: .medium
                    )

                    Text(presentation.heartCaption)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(presentation.theme.color.opacity(0.85))
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 12)

            Image(systemName: "chevron.right")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.black.opacity(0.36))
        }
        .padding(18)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.white.opacity(0.72))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(.white.opacity(0.82), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.07), radius: 22, x: 0, y: 12)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview("Album Card") {
    AlbumCardView(
        presentation: AlbumCardPresentation(
            id: UUID(),
            name: "Kaede",
            iconData: nil,
            theme: .red,
            memoryCountText: "思い出 12",
            latestShopText: "最近 カフェ・ミモザ",
            heartProgress: 0.64,
            heartCaption: "定番 2ヶ所"
        )
    )
    .padding(24)
    .background(MealoryBackground())
}
#endif
