import SwiftUI

struct MoodTagPickerView: View {
    let tags: [String]
    @Binding var selection: Set<String>
    var tint: Color = .mealoryRed

    private let columns = [
        GridItem(.adaptive(minimum: 104), spacing: 10)
    ]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
            ForEach(tags, id: \.self) { tag in
                Button {
                    toggle(tag)
                } label: {
                    Text(tag)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(selection.contains(tag) ? .white : Color.mealoryInk.opacity(0.68))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(selection.contains(tag) ? tint : .white.opacity(0.72), in: Capsule())
                        .overlay {
                            Capsule()
                                .stroke(selection.contains(tag) ? tint.opacity(0.2) : Color.mealoryLine, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func toggle(_ tag: String) {
        if selection.contains(tag) {
            selection.remove(tag)
        } else {
            selection.insert(tag)
        }
    }
}

#if DEBUG
#Preview("Mood Tags") {
    @Previewable @State var selection: Set<String> = ["特別"]
    MoodTagPickerView(
        tags: ["楽しかった", "落ち着いた", "特別", "また行きたい", "定番にしたい"],
        selection: $selection,
        tint: .mealoryRed
    )
    .padding(24)
    .background(MealoryBackground())
}
#endif
