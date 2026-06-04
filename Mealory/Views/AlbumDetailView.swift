import SwiftData
import SwiftUI

struct AlbumDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var album: PartnerAlbum

    @StateObject private var viewModel = AlbumDetailViewModel()
    @State private var isShowingEditSheet = false
    @State private var isShowingPhotoChangeSheet = false
    @State private var isShowingDeleteAlert = false
    @State private var actionErrorMessage: String?

    private var theme: MealoryTheme {
        .from(album.themeColorName)
    }

    private var shops: [ShopMemory] {
        viewModel.sortedShops(from: album)
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            MealoryBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    titleBar

                    if shops.isEmpty {
                        EmptyShopMemoriesView(theme: theme) {
                            AddMemoryView(album: album)
                        }
                        .padding(.top, 34)
                    } else {
                        shopList
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 18)
                .padding(.bottom, 112)
            }

            NavigationLink {
                AddMemoryView(album: album)
            } label: {
                FloatingAddButton()
            }
            .buttonStyle(.plain)
            .padding(.trailing, 24)
            .padding(.bottom, 28)
            .accessibilityLabel("思い出を記録")
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $isShowingEditSheet) {
            AlbumEditView(album: album)
        }
        .sheet(isPresented: $isShowingPhotoChangeSheet) {
            PhotoChangeSheet(
                title: "写真を変更",
                currentPhotoData: album.iconData,
                tint: theme.color,
                symbolName: "person.2.fill",
                previewStyle: .circle,
                savePhoto: updateAlbumPhoto
            )
        }
        .alert("この人を削除しますか？", isPresented: $isShowingDeleteAlert) {
            Button("キャンセル", role: .cancel) {}
            Button("削除", role: .destructive) {
                deleteAlbum()
            }
        } message: {
            Text("この人に紐づくお店と思い出も削除されます。この操作は取り消せません。")
        }
        .alert("操作できませんでした", isPresented: Binding(
            get: { actionErrorMessage != nil },
            set: { if !$0 { actionErrorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(actionErrorMessage ?? "")
        }
    }

    private var titleBar: some View {
        VStack(spacing: 12) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.mealoryInk)
                        .frame(width: 42, height: 42)
                }
                .buttonStyle(.plain)

                Spacer()

                albumActionMenu
            }

            VStack(spacing: 8) {
                CircularImageView(
                    data: album.iconData,
                    size: 72,
                    symbolName: "person.2.fill",
                    tint: theme.color
                )

                Text("\(album.name)との思い出")
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(Color.mealoryInk)

                if !album.intro.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(album.intro)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.black.opacity(0.46))
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                }

                HStack(spacing: 18) {
                    Text("お店 \(album.shops.count)ヶ所")
                    Text("思い出 \(album.memoryCount)")
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.black.opacity(0.50))
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var albumActionMenu: some View {
        Menu {
            Button {
                isShowingEditSheet = true
            } label: {
                Label("編集", systemImage: "pencil")
            }

            Button {
                isShowingPhotoChangeSheet = true
            } label: {
                Label("写真を変更", systemImage: "photo")
            }

            Button(role: .destructive) {
                isShowingDeleteAlert = true
            } label: {
                Label("削除", systemImage: "trash")
            }
        } label: {
            IconCircleButton(symbolName: "ellipsis")
        }
        .accessibilityLabel("人の操作メニュー")
    }

    private var shopList: some View {
        VStack(spacing: 14) {
            ForEach(shops) { shop in
                NavigationLink {
                    ShopDetailView(shopMemory: shop)
                } label: {
                    ShopMemoryCardView(
                        presentation: viewModel.presentation(for: shop, theme: theme)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func updateAlbumPhoto(_ data: Data) throws {
        album.iconData = data
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    private func deleteAlbum() {
        modelContext.delete(album)
        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            actionErrorMessage = "人のデータを削除できませんでした。もう一度お試しください。"
            print("Mealory AlbumDetailView delete failed: \(error)")
        }
    }
}

private struct EmptyShopMemoriesView<Destination: View>: View {
    let theme: MealoryTheme
    @ViewBuilder let destination: () -> Destination

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(theme.color.opacity(0.08))
                    .frame(width: 76, height: 76)

                Image(systemName: "fork.knife.circle")
                    .font(.system(size: 35, weight: .light))
                    .foregroundStyle(theme.color.opacity(0.76))
            }

            VStack(spacing: 8) {
                Text("まだこの人との思い出はありません")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.mealoryInk)
                    .multilineTextAlignment(.center)

                Text("最初のお店を記録してみましょう")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.black.opacity(0.48))
            }

            NavigationLink {
                destination()
            } label: {
                Text("思い出を記録")
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 26)
        .padding(.vertical, 32)
        .mealoryCard(cornerRadius: 24)
    }
}

#if DEBUG
#Preview("Album Detail") {
    AlbumDetailPreviewSupport.makeView()
}

@MainActor
private enum AlbumDetailPreviewSupport {
    static func makeView() -> AnyView {
        do {
            let container = try makeContainer()
            let album = makeAlbum()
            container.mainContext.insert(album)
            return AnyView(
                NavigationStack {
                    AlbumDetailView(album: album)
                }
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
            "AlbumDetailPreview",
            schema: schema,
            isStoredInMemoryOnly: true,
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    private static func makeAlbum() -> PartnerAlbum {
        let album = PartnerAlbum(name: "Kaede", intro: "夜カフェの記録", themeColorName: "red")
        let cafe = makeShop(name: "カフェ・ミモザ", visitCount: 4, daysAgo: 1, album: album)
        let ramen = makeShop(name: "夜のラーメン屋さん", visitCount: 2, daysAgo: 8, album: album)
        let restaurant = makeShop(name: "海沿いのレストラン", visitCount: 1, daysAgo: 18, album: album)
        album.shops.append(contentsOf: [cafe, ramen, restaurant])
        return album
    }

    private static func makeShop(name: String, visitCount: Int, daysAgo: Int, album: PartnerAlbum) -> ShopMemory {
        let shop = ShopMemory(name: name, category: "お店", album: album)
        for index in 0..<visitCount {
            let date = Date().addingTimeInterval(-86_400 * Double(daysAgo + index * 6))
            shop.memories.append(
                Memory(
                    note: "",
                    date: date,
                    placeName: name,
                    latitude: shop.latitude,
                    longitude: shop.longitude,
                    shop: shop
                )
            )
        }
        shop.refreshStatus()
        return shop
    }
}
#endif
