import SwiftData
import SwiftUI

struct MemoriesView: View {
    @Query(sort: \PartnerAlbum.createdAt, order: .reverse)
    private var albums: [PartnerAlbum]

    @StateObject private var viewModel = MemoriesViewModel()

    private var visibleAlbums: [PartnerAlbum] {
        viewModel.visibleAlbums(from: albums)
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                MealoryBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        header

                        if visibleAlbums.isEmpty {
                            MemoriesEmptyStateView()
                                .padding(.top, 44)
                        } else {
                            VStack(spacing: 16) {
                                ForEach(visibleAlbums) { album in
                                    NavigationLink {
                                        AlbumDetailView(album: album)
                                    } label: {
                                        AlbumCardView(
                                            presentation: viewModel.presentation(for: album)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 28)
                    .padding(.bottom, 112)
                }

                NavigationLink {
                    CreateAlbumView()
                } label: {
                    FloatingAddButton()
                }
                .buttonStyle(.plain)
                .padding(.trailing, 24)
                .padding(.bottom, 28)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Memories")
                    .font(.system(size: 29, weight: .bold))
                    .foregroundStyle(Color.mealoryInk)

                Text("大切な人との食のアルバム")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.black.opacity(0.42))
            }

            Spacer()

            NavigationLink {
                MemoriesMapView()
            } label: {
                IconCircleButton(symbolName: "map")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("思い出MAP")
        }
    }
}

private struct MemoriesEmptyStateView: View {
    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.mealoryRed.opacity(0.08))
                    .frame(width: 72, height: 72)

                Image(systemName: "heart.text.square")
                    .font(.system(size: 32, weight: .light))
                    .foregroundStyle(Color.mealoryRed.opacity(0.78))
            }

            Text("まだアルバムがありません")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.mealoryInk)

            Text("右下の＋から、最初の思い出アルバムを作れます。")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.black.opacity(0.48))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 28)
        .padding(.vertical, 34)
        .mealoryCard(cornerRadius: 24)
    }
}

#if DEBUG
#Preview("Memories") {
    MemoriesPreviewSupport.makeView()
}

@MainActor
private enum MemoriesPreviewSupport {
    static func makeView() -> AnyView {
        do {
            let container = try makeContainer()
            return AnyView(
                MemoriesView()
                    .modelContainer(container)
            )
        } catch {
            return AnyView(
                Text(error.localizedDescription)
                    .padding()
                    .background(MealoryBackground())
            )
        }
    }

    private static func makeContainer() throws -> ModelContainer {
        let schema = Schema([
            PartnerAlbum.self,
            ShopMemory.self,
            Memory.self
        ])
        let configuration = ModelConfiguration(
            "MealoryPreview",
            schema: schema,
            isStoredInMemoryOnly: true,
            cloudKitDatabase: .none
        )
        let container = try ModelContainer(for: schema, configurations: [configuration])
        insertPreviewData(into: container.mainContext)
        return container
    }

    private static func insertPreviewData(into context: ModelContext) {
        let kaede = PartnerAlbum(name: "Kaede", intro: "夜カフェの記録", themeColorName: "red")
        let cafe = ShopMemory(
            name: "カフェ・ミモザ",
            address: "Tokyo",
            category: "カフェ",
            latitude: 35.681236,
            longitude: 139.767125,
            album: kaede
        )
        let ramen = ShopMemory(
            name: "夜のラーメン屋さん",
            address: "Tokyo",
            category: "ラーメン",
            latitude: 35.6895,
            longitude: 139.6917,
            album: kaede
        )

        cafe.memories.append(
            Memory(
                note: "雨の日に寄った静かな夜。",
                date: .now.addingTimeInterval(-86_400 * 2),
                placeName: cafe.name,
                latitude: cafe.latitude,
                longitude: cafe.longitude,
                shop: cafe
            )
        )
        cafe.memories.append(
            Memory(
                note: "窓際の席でケーキを食べた。",
                date: .now.addingTimeInterval(-86_400 * 10),
                placeName: cafe.name,
                latitude: cafe.latitude,
                longitude: cafe.longitude,
                shop: cafe
            )
        )
        ramen.memories.append(
            Memory(
                note: "帰り道の一杯。",
                date: .now.addingTimeInterval(-86_400 * 18),
                placeName: ramen.name,
                latitude: ramen.latitude,
                longitude: ramen.longitude,
                shop: ramen
            )
        )
        cafe.refreshStatus()
        ramen.refreshStatus()
        kaede.shops.append(contentsOf: [cafe, ramen])

        let haruto = PartnerAlbum(name: "Haruto", intro: "休日ランチ", themeColorName: "mint")
        context.insert(kaede)
        context.insert(haruto)
    }
}
#endif
