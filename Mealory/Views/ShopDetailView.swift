import MapKit
import SwiftData
import SwiftUI

struct ShopDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var shopMemory: ShopMemory

    @StateObject private var viewModel = ShopDetailViewModel()
    @State private var isShowingEditSheet = false
    @State private var isShowingPhotoChangeSheet = false
    @State private var isShowingDeleteAlert = false
    @State private var actionErrorMessage: String?

    private var theme: MealoryTheme {
        .from(shopMemory.album?.themeColorName ?? "red")
    }

    private var presentation: ShopDetailPresentation {
        viewModel.presentation(for: shopMemory)
    }

    var body: some View {
        ZStack {
            MealoryBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 26) {
                    titleBar
                    shopInfoSection
                    heartSection
                    MemoryPhotoStripView(photos: presentation.photoItems)
                    MemoryTimelineView(memories: presentation.memoryItems, tint: theme.color)
                    mapSection
                    addMemoryButton
                }
                .padding(.horizontal, 24)
                .padding(.top, 18)
                .padding(.bottom, 52)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            shopMemory.refreshStatus()
        }
        .sheet(isPresented: $isShowingEditSheet) {
            ShopEditView(shopMemory: shopMemory)
        }
        .sheet(isPresented: $isShowingPhotoChangeSheet) {
            PhotoChangeSheet(
                title: "写真を変更",
                currentPhotoData: shopMemory.photoData,
                tint: theme.color,
                symbolName: "fork.knife",
                previewStyle: .rounded,
                savePhoto: updateShopPhoto
            )
        }
        .alert("このお店を削除しますか？", isPresented: $isShowingDeleteAlert) {
            Button("キャンセル", role: .cancel) {}
            Button("削除", role: .destructive) {
                deleteShop()
            }
        } message: {
            Text("このお店に紐づく思い出も削除されます。この操作は取り消せません。")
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

                shopActionMenu
            }

            VStack(spacing: 9) {
                Text(presentation.name)
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(Color.mealoryInk)
                    .multilineTextAlignment(.center)

                if !presentation.address.isEmpty {
                    Text(presentation.address)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.black.opacity(0.46))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }

                Text("最新訪問 \(presentation.latestVisitText)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.black.opacity(0.50))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.72), in: Capsule())
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var shopActionMenu: some View {
        Menu {
            Button {
                isShowingEditSheet = true
            } label: {
                Label("お店情報を編集", systemImage: "pencil")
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
        .accessibilityLabel("お店の操作メニュー")
    }

    @ViewBuilder
    private var shopInfoSection: some View {
        let trimmedCategory = presentation.category.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMemo = presentation.memo.trimmingCharacters(in: .whitespacesAndNewlines)

        if !trimmedCategory.isEmpty || !trimmedMemo.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionLabel(title: "お店情報")

                VStack(alignment: .leading, spacing: 10) {
                    if !trimmedCategory.isEmpty {
                        Label(trimmedCategory, systemImage: "tag.fill")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(theme.color)
                    }

                    if !trimmedMemo.isEmpty {
                        Text(trimmedMemo)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.black.opacity(0.58))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(18)
            .mealoryCard(cornerRadius: 22)
        }
    }

    private var heartSection: some View {
        ShopHeartProgressView(
            progress: presentation.progress,
            progressText: presentation.progressText,
            statusText: presentation.statusText,
            visitCountText: presentation.visitCountText,
            milestoneText: presentation.milestoneText,
            tint: theme.color
        )
    }

    @ViewBuilder
    private var mapSection: some View {
        if let coordinate = presentation.coordinate {
            ShopMapPreviewView(
                shopName: presentation.name,
                address: presentation.address,
                coordinate: coordinate,
                tint: theme.color
            )
        }
    }

    @ViewBuilder
    private var addMemoryButton: some View {
        if let album = shopMemory.album {
            NavigationLink {
                AddMemoryView(album: album, existingShop: shopMemory)
            } label: {
                Text("思い出を記録")
            }
            .buttonStyle(PrimaryButtonStyle())
        }
    }

    private func updateShopPhoto(_ data: Data) throws {
        shopMemory.photoData = data
        shopMemory.updatedAt = .now
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    private func deleteShop() {
        shopMemory.album?.shops.removeAll { $0.id == shopMemory.id }
        modelContext.delete(shopMemory)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            actionErrorMessage = "お店のデータを削除できませんでした。もう一度お試しください。"
            print("Mealory ShopDetailView delete failed: \(error)")
        }
    }
}

#if DEBUG
#Preview("Shop Detail") {
    ShopDetailPreviewSupport.makeView()
}

@MainActor
private enum ShopDetailPreviewSupport {
    static func makeView() -> AnyView {
        do {
            let container = try makeContainer()
            let album = PartnerAlbum(name: "Kaede", intro: "夜カフェの記録", themeColorName: "red")
            let shop = ShopMemory(
                name: "カフェ・ミモザ",
                address: "東京都千代田区丸の内",
                category: "カフェ",
                latitude: 35.681236,
                longitude: 139.767125,
                album: album
            )
            shop.memories.append(
                Memory(
                    note: "星評価: 4/5\n気分: 落ち着いた、また行きたい\n\n窓際の席で、ゆっくり話した日。",
                    date: .now.addingTimeInterval(-86_400),
                    placeName: shop.name,
                    latitude: shop.latitude,
                    longitude: shop.longitude,
                    shop: shop
                )
            )
            shop.memories.append(
                Memory(
                    note: "星評価: 5/5\n気分: 特別\n\n帰る前にもう一杯だけ飲んだ。",
                    date: .now.addingTimeInterval(-86_400 * 8),
                    placeName: shop.name,
                    latitude: shop.latitude,
                    longitude: shop.longitude,
                    shop: shop
                )
            )
            shop.refreshStatus()
            album.shops.append(shop)
            container.mainContext.insert(album)
            return AnyView(
                NavigationStack {
                    ShopDetailView(shopMemory: shop)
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
            "ShopDetailPreview",
            schema: schema,
            isStoredInMemoryOnly: true,
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
#endif
