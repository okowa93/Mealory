import SwiftUI

struct MemoryPhotoStripView: View {
    let photos: [MemoryPhotoItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel(title: "写真")

            if photos.isEmpty {
                Text("写真つきの記録はまだありません")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.black.opacity(0.46))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .mealoryCard(cornerRadius: 18)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(photos) { photo in
                            VStack(alignment: .leading, spacing: 7) {
                                RoundedPhotoView(data: photo.data, width: 104, height: 92, cornerRadius: 15)

                                Text(photo.dateText)
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(.black.opacity(0.52))
                            }
                        }
                    }
                }
            }
        }
    }
}

#if DEBUG
#Preview("Memory Photo Strip") {
    MemoryPhotoStripView(photos: [])
        .padding(24)
        .background(MealoryBackground())
}
#endif
