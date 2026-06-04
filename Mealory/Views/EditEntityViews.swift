import PhotosUI
import SwiftData
import SwiftUI

struct AlbumEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var album: PartnerAlbum

    @State private var name: String
    @State private var intro: String
    @State private var selectedTheme: MealoryTheme
    @State private var saveErrorMessage: String?

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(album: PartnerAlbum) {
        self.album = album
        _name = State(initialValue: album.name)
        _intro = State(initialValue: album.intro)
        _selectedTheme = State(initialValue: .from(album.themeColorName))
    }

    var body: some View {
        ZStack {
            MealoryBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 26) {
                    titleBar
                    formSection
                    saveButton
                }
                .padding(.horizontal, 24)
                .padding(.top, 18)
                .padding(.bottom, 34)
            }
        }
        .alert("保存できませんでした", isPresented: Binding(
            get: { saveErrorMessage != nil },
            set: { if !$0 { saveErrorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveErrorMessage ?? "")
        }
    }

    private var titleBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.mealoryInk)
                    .frame(width: 42, height: 42)
            }
            .buttonStyle(.plain)

            Spacer()

            Text("人の情報を編集")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.mealoryInk)

            Spacer()

            Color.clear
                .frame(width: 42, height: 42)
        }
    }

    private var formSection: some View {
        VStack(spacing: 22) {
            inputSection("名前") {
                TextField("名前を入力", text: $name)
                    .textInputAutocapitalization(.words)
                    .padding(16)
                    .background(.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            inputSection("紹介・メモ") {
                TextField("この人との思い出をひとこと...", text: $intro, axis: .vertical)
                    .lineLimit(4, reservesSpace: true)
                    .padding(16)
                    .background(.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 14) {
                SectionLabel(title: "テーマカラー")

                HStack(spacing: 20) {
                    ForEach(MealoryTheme.allCases) { theme in
                        Button {
                            selectedTheme = theme
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(theme.color)
                                    .frame(width: 38, height: 38)

                                if selectedTheme == theme {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(.white)
                                }
                            }
                            .overlay {
                                Circle()
                                    .stroke(.white, lineWidth: selectedTheme == theme ? 3 : 0)
                                    .shadow(color: theme.color.opacity(0.35), radius: selectedTheme == theme ? 8 : 0)
                            }
                            .accessibilityLabel(theme.label)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var saveButton: some View {
        Button("保存する") {
            saveAlbum()
        }
        .buttonStyle(PrimaryButtonStyle(disabled: !canSave))
        .disabled(!canSave)
    }

    private func inputSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: title)
            content()
                .font(.system(size: 14, weight: .medium))
        }
    }

    private func saveAlbum() {
        album.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        album.intro = intro.trimmingCharacters(in: .whitespacesAndNewlines)
        album.themeColorName = selectedTheme.rawValue

        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            saveErrorMessage = "人の情報を保存できませんでした。もう一度お試しください。"
            print("Mealory AlbumEditView save failed: \(error)")
        }
    }
}

struct ShopEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var shopMemory: ShopMemory

    @State private var name: String
    @State private var address: String
    @State private var category: String
    @State private var memo: String
    @State private var saveErrorMessage: String?

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(shopMemory: ShopMemory) {
        self.shopMemory = shopMemory
        _name = State(initialValue: shopMemory.name)
        _address = State(initialValue: shopMemory.address)
        _category = State(initialValue: shopMemory.category)
        _memo = State(initialValue: shopMemory.memo ?? "")
    }

    var body: some View {
        ZStack {
            MealoryBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 26) {
                    titleBar
                    formSection
                    saveButton
                }
                .padding(.horizontal, 24)
                .padding(.top, 18)
                .padding(.bottom, 34)
            }
        }
        .alert("保存できませんでした", isPresented: Binding(
            get: { saveErrorMessage != nil },
            set: { if !$0 { saveErrorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveErrorMessage ?? "")
        }
    }

    private var titleBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.mealoryInk)
                    .frame(width: 42, height: 42)
            }
            .buttonStyle(.plain)

            Spacer()

            Text("お店情報を編集")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.mealoryInk)

            Spacer()

            Color.clear
                .frame(width: 42, height: 42)
        }
    }

    private var formSection: some View {
        VStack(spacing: 22) {
            inputSection("店名") {
                TextField("店名を入力", text: $name)
                    .textInputAutocapitalization(.words)
                    .padding(16)
                    .background(.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            inputSection("住所") {
                TextField("住所を入力", text: $address, axis: .vertical)
                    .lineLimit(3, reservesSpace: true)
                    .padding(16)
                    .background(.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            inputSection("ジャンル") {
                TextField("例：カフェ、レストラン", text: $category)
                    .textInputAutocapitalization(.words)
                    .padding(16)
                    .background(.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            inputSection("メモ") {
                ZStack(alignment: .topLeading) {
                    if memo.isEmpty {
                        Text("お店についてのメモ...")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.black.opacity(0.34))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 18)
                    }

                    TextEditor(text: $memo)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.mealoryInk)
                        .scrollContentBackground(.hidden)
                        .padding(12)
                        .frame(minHeight: 120)
                        .background(.clear)
                }
                .background(.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }

    private var saveButton: some View {
        Button("保存する") {
            saveShop()
        }
        .buttonStyle(PrimaryButtonStyle(disabled: !canSave))
        .disabled(!canSave)
    }

    private func inputSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: title)
            content()
                .font(.system(size: 14, weight: .medium))
        }
    }

    private func saveShop() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let previousName = shopMemory.name

        shopMemory.name = trimmedName
        shopMemory.address = address.trimmingCharacters(in: .whitespacesAndNewlines)
        shopMemory.category = category.trimmingCharacters(in: .whitespacesAndNewlines)
        shopMemory.memo = memo.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
        shopMemory.updatedAt = .now

        if previousName != trimmedName {
            for memory in shopMemory.memories {
                memory.placeName = trimmedName
            }
        }

        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            saveErrorMessage = "お店情報を保存できませんでした。もう一度お試しください。"
            print("Mealory ShopEditView save failed: \(error)")
        }
    }
}

struct PhotoChangeSheet: View {
    @Environment(\.dismiss) private var dismiss

    let title: String
    let currentPhotoData: Data?
    let tint: Color
    let symbolName: String
    let previewStyle: PhotoPreviewStyle
    let savePhoto: (Data) throws -> Void

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var previewData: Data?
    @State private var saveErrorMessage: String?

    private var displayData: Data? {
        previewData ?? currentPhotoData
    }

    var body: some View {
        ZStack {
            MealoryBackground()

            VStack(spacing: 26) {
                titleBar

                photoPreview

                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Text("写真を選択")
                }
                .buttonStyle(PrimaryButtonStyle())

                Text("選択した写真にすぐ差し替わります")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.black.opacity(0.44))

                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 34)
        }
        .task(id: selectedPhotoItem) {
            await loadAndSaveSelectedPhoto()
        }
        .alert("写真を変更できませんでした", isPresented: Binding(
            get: { saveErrorMessage != nil },
            set: { if !$0 { saveErrorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveErrorMessage ?? "")
        }
    }

    private var titleBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.mealoryInk)
                    .frame(width: 42, height: 42)
            }
            .buttonStyle(.plain)

            Spacer()

            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.mealoryInk)

            Spacer()

            Color.clear
                .frame(width: 42, height: 42)
        }
    }

    @ViewBuilder
    private var photoPreview: some View {
        switch previewStyle {
        case .circle:
            CircularImageView(
                data: displayData,
                size: 156,
                symbolName: symbolName,
                tint: tint
            )
        case .rounded:
            RoundedPhotoView(
                data: displayData,
                width: 188,
                height: 148,
                cornerRadius: 24
            )
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(0.9), lineWidth: 1)
            }
        }
    }

    private func loadAndSaveSelectedPhoto() async {
        guard let selectedPhotoItem else { return }
        do {
            guard let data = try await selectedPhotoItem.loadTransferable(type: Data.self) else {
                saveErrorMessage = "写真を読み込めませんでした。別の写真を選んでください。"
                return
            }
            previewData = data
            try savePhoto(data)
            dismiss()
        } catch {
            saveErrorMessage = "写真の保存に失敗しました。もう一度お試しください。"
            print("Mealory PhotoChangeSheet save failed: \(error)")
        }
    }
}

enum PhotoPreviewStyle {
    case circle
    case rounded
}

private extension String {
    var nilIfEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
