import SwiftUI

struct MemoryTimelineView: View {
    let memories: [MemoryTimelineItem]
    var tint: Color = .mealoryRed

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel(title: "訪問履歴")

            if memories.isEmpty {
                Text("まだ訪問履歴がありません")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.black.opacity(0.46))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .mealoryCard(cornerRadius: 18)
            } else {
                VStack(spacing: 10) {
                    ForEach(memories) { memory in
                        MemoryTimelineRow(memory: memory, tint: tint)
                    }
                }
            }
        }
    }
}

private struct MemoryTimelineRow: View {
    let memory: MemoryTimelineItem
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "heart.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: 30, height: 30)
                .background(tint.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 10) {
                    Text(memory.dateText)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.mealoryInk)

                    if memory.rating > 0 {
                        HStack(spacing: 2) {
                            ForEach(0..<memory.rating, id: \.self) { _ in
                                Image(systemName: "star.fill")
                                    .font(.system(size: 9, weight: .bold))
                            }
                        }
                        .foregroundStyle(tint)
                    }
                }

                if !memory.moodTags.isEmpty {
                    FlowTagLayout(tags: memory.moodTags, tint: tint)
                }

                if !memory.memoText.isEmpty {
                    Text(memory.memoText)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.black.opacity(0.56))
                        .lineSpacing(3)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(.white.opacity(0.66), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.72), lineWidth: 1)
        }
    }
}

private struct FlowTagLayout: View {
    let tags: [String]
    let tint: Color

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 76), spacing: 6)], alignment: .leading, spacing: 6) {
            ForEach(tags, id: \.self) { tag in
                Text(tag)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(tint)
                    .lineLimit(1)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(tint.opacity(0.10), in: Capsule())
            }
        }
    }
}

#if DEBUG
#Preview("Memory Timeline") {
    MemoryTimelineView(
        memories: [
            MemoryTimelineItem(
                id: UUID(),
                dateText: "2026.05.28",
                memoText: "窓際の席で、ゆっくり話した日。",
                moodTags: ["落ち着いた", "また行きたい"],
                rating: 4
            )
        ],
        tint: .mealoryRed
    )
    .padding(24)
    .background(MealoryBackground())
}
#endif
