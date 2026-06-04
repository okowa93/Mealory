import SwiftUI

struct StarRatingView: View {
    @Binding var rating: Int
    var tint: Color = .mealoryRed
    var maximumRating: Int = 5

    var body: some View {
        HStack(spacing: 10) {
            ForEach(1...maximumRating, id: \.self) { value in
                Button {
                    rating = rating == value ? 0 : value
                } label: {
                    Image(systemName: value <= rating ? "star.fill" : "star")
                        .font(.system(size: 25, weight: .semibold))
                        .foregroundStyle(value <= rating ? tint : .black.opacity(0.18))
                        .frame(width: 36, height: 36)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(value)つ星")
            }
        }
    }
}

#if DEBUG
#Preview("Star Rating") {
    @Previewable @State var rating = 3
    StarRatingView(rating: $rating, tint: .mealoryRed)
        .padding(24)
        .background(MealoryBackground())
}
#endif
