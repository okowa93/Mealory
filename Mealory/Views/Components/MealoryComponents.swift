import PhotosUI
import SwiftUI

struct MealoryBackground: View {
    var body: some View {
        ZStack {
            Color.mealoryPaper
            LinearGradient(
                colors: [
                    Color.white.opacity(0.95),
                    Color(red: 0.98, green: 0.96, blue: 0.93).opacity(0.72),
                    Color.white.opacity(0.96)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .ignoresSafeArea()
    }
}

struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 22

    func body(content: Content) -> some View {
        content
            .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.78), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.08), radius: 22, x: 0, y: 12)
    }
}

extension View {
    func mealoryCard(cornerRadius: CGFloat = 22) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius))
    }
}

struct CircularImageView: View {
    let data: Data?
    var size: CGFloat
    var symbolName: String = "person.fill"
    var tint: Color = .mealoryRed

    var body: some View {
        ZStack {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Circle()
                    .fill(tint.opacity(0.12))
                Image(systemName: symbolName)
                    .font(.system(size: size * 0.36, weight: .semibold))
                    .foregroundStyle(tint.opacity(0.75))
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay {
            Circle()
                .stroke(.white.opacity(0.9), lineWidth: 1)
        }
    }
}

struct RoundedPhotoView: View {
    let data: Data?
    var width: CGFloat
    var height: CGFloat
    var cornerRadius: CGFloat = 16

    var body: some View {
        ZStack {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [
                        Color.black.opacity(0.08),
                        Color.mealoryRed.opacity(0.12)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "fork.knife")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(.black.opacity(0.35))
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct FloatingAddButton: View {
    var body: some View {
        Image(systemName: "plus")
            .font(.system(size: 26, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: 58, height: 58)
            .background(
                Circle()
                    .fill(Color.mealoryRed)
                    .shadow(color: Color.mealoryRed.opacity(0.34), radius: 18, x: 0, y: 10)
            )
            .accessibilityLabel("追加")
    }
}

struct IconCircleButton: View {
    let symbolName: String

    var body: some View {
        Image(systemName: symbolName)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(Color.mealoryInk)
            .frame(width: 42, height: 42)
            .background(.white.opacity(0.76), in: Circle())
            .overlay {
                Circle()
                    .stroke(.white.opacity(0.92), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.05), radius: 12, x: 0, y: 8)
    }
}

struct HeartIconView: View {
    let progress: Double
    var size: CGFloat
    var tint: Color = .mealoryRed
    var outlineColor: Color = Color.black.opacity(0.2)
    var weight: Font.Weight = .regular

    private var clampedProgress: CGFloat {
        CGFloat(min(max(progress, 0), 1))
    }

    var body: some View {
        LiquidHeartProgressView(
            progress: Double(clampedProgress),
            title: "",
            tint: tint,
            showsText: false
        )
        .frame(width: size, height: size, alignment: .center)
        .fixedSize()
        .overlay {
            HeartShape()
                .stroke(outlineColor.opacity(0.42), lineWidth: max(0.6, size * 0.025))
        }
        .shadow(
            color: tint.opacity(clampedProgress > 0.65 ? 0.22 : 0),
            radius: size * 0.22,
            x: 0,
            y: size * 0.08
        )
        .accessibilityHidden(true)
    }
}

struct HeartProgressRow: View {
    let progress: Double
    var tint: Color = .mealoryRed

    var body: some View {
        HStack(spacing: 8) {
            HeartIconView(
                progress: progress,
                size: 30,
                tint: tint,
                outlineColor: Color.black.opacity(0.2),
                weight: .regular
            )

            Text("\(Int((progress * 100).rounded()))%")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(tint)
        }
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var disabled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(disabled ? Color.black.opacity(0.28) : Color.mealoryInk, in: Capsule())
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

struct SectionLabel: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(Color.mealoryInk)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
