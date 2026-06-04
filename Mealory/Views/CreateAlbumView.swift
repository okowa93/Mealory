import PhotosUI
import SwiftData
import SwiftUI

struct CreateAlbumView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var iconData: Data?
    @State private var name = ""
    @State private var intro = ""
    @State private var selectedTheme: MealoryTheme = .red
    @State private var saveErrorMessage: String?

    private var canCreate: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        ZStack {
            MealoryBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    titleBar

                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        AlbumIconPickerLabel(
                            iconData: iconData,
                            themeColor: selectedTheme.color
                        )
                    }
                    .buttonStyle(.plain)

                    VStack(spacing: 22) {
                        inputSection("名前") {
                            TextField("名前を入力（例：Kaede）", text: $name)
                                .textInputAutocapitalization(.words)
                                .padding(16)
                                .background(.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }

                        inputSection("紹介（任意）") {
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

                    Button("作成する") {
                        createAlbum()
                    }
                    .buttonStyle(PrimaryButtonStyle(disabled: !canCreate))
                    .disabled(!canCreate)
                }
                .padding(.horizontal, 24)
                .padding(.top, 18)
                .padding(.bottom, 32)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task(id: selectedPhotoItem) {
            await loadIconData()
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
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.mealoryInk)
                    .frame(width: 42, height: 42)
            }

            Spacer()

            Text("新しいアルバムを作成")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.mealoryInk)

            Spacer()

            Color.clear
                .frame(width: 42, height: 42)
        }
    }

    private func inputSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: title)
            content()
                .font(.system(size: 14, weight: .medium))
        }
    }

    private func loadIconData() async {
        guard let selectedPhotoItem else { return }
        iconData = try? await selectedPhotoItem.loadTransferable(type: Data.self)
    }

    private func createAlbum() {
        let album = PartnerAlbum(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            intro: intro.trimmingCharacters(in: .whitespacesAndNewlines),
            themeColorName: selectedTheme.rawValue,
            iconData: iconData
        )
        modelContext.insert(album)
        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.delete(album)
            saveErrorMessage = "アルバムの保存に失敗しました。もう一度お試しください。"
            print("Mealory CreateAlbumView save failed: \(error)")
        }
    }
}

private struct AlbumIconPickerLabel: View {
    let iconData: Data?
    let themeColor: Color

    var body: some View {
        if iconData != nil {
            CircularImageView(
                data: iconData,
                size: 154,
                symbolName: "camera",
                tint: themeColor
            )
        } else {
            ZStack {
                Circle()
                    .fill(themeColor.opacity(0.12))

                VStack(spacing: 6) {
                    Image(systemName: "camera")
                        .font(.system(size: 28, weight: .medium))

                    Text("写真を選択")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundStyle(.black.opacity(0.58))
            }
            .frame(width: 154, height: 154)
            .overlay {
                Circle()
                    .stroke(.white.opacity(0.9), lineWidth: 1)
            }
        }
    }
}
