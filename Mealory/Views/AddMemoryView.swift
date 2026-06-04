import MapKit
import PhotosUI
import SwiftData
import SwiftUI

struct AddMemoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var album: PartnerAlbum
    var existingShop: ShopMemory?

    @StateObject private var viewModel: AddMemoryViewModel
    @StateObject private var searchModel = PlaceSearchViewModel()
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var cameraPosition: MapCameraPosition = .region(.mealoryAddMemoryDefault)

    private var theme: MealoryTheme {
        .from(album.themeColorName)
    }

    private var canSave: Bool {
        viewModel.canSave(existingShop: existingShop, selectedPlace: searchModel.selectedPlace)
    }

    init(album: PartnerAlbum, existingShop: ShopMemory? = nil) {
        self.album = album
        self.existingShop = existingShop
        _viewModel = StateObject(wrappedValue: AddMemoryViewModel(existingShop: existingShop))
    }

    var body: some View {
        ZStack {
            MealoryBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    titleBar
                    photoSection
                    placeSearchSection
                    dateSection
                    moodSection
                    ratingSection
                    memoSection
                    saveButton
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 34)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task(id: selectedPhotoItem) {
            await loadSelectedPhoto()
        }
        .onAppear {
            prepareExistingShopIfNeeded()
        }
        .onChange(of: searchModel.query) { _, newValue in
            guard existingShop == nil else { return }
            viewModel.shopName = newValue
            searchModel.scheduleSearch()
        }
        .alert("保存できませんでした", isPresented: Binding(
            get: { viewModel.saveErrorMessage != nil },
            set: { if !$0 { viewModel.saveErrorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.saveErrorMessage ?? "")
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

            Text("新しい思い出を記録")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.mealoryInk)

            Spacer()

            Color.clear
                .frame(width: 42, height: 42)
        }
    }

    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: "写真")

            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                ZStack {
                    if let data = photoData {
                        RoundedPhotoView(data: data, width: 112, height: 112, cornerRadius: 18)
                    } else {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(.white.opacity(0.74))
                            .frame(width: 112, height: 112)
                            .overlay {
                                VStack(spacing: 8) {
                                    Image(systemName: "photo.badge.plus")
                                        .font(.system(size: 24, weight: .medium))
                                    Text("写真を追加")
                                        .font(.system(size: 11, weight: .bold))
                                }
                                .foregroundStyle(.black.opacity(0.48))
                            }
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var placeSearchSection: some View {
        inputSection("お店・場所") {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    TextField("お店名を検索", text: $searchModel.query)
                        .font(.system(size: 14, weight: .medium))
                        .textInputAutocapitalization(.words)
                        .submitLabel(.search)
                        .disabled(existingShop != nil)
                        .onSubmit {
                            Task { await searchModel.searchImmediately() }
                        }

                    Button {
                        Task { await searchModel.searchImmediately() }
                    } label: {
                        Image(systemName: searchModel.isSearching ? "hourglass" : "magnifyingglass")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.mealoryInk)
                            .frame(width: 30, height: 30)
                    }
                    .buttonStyle(.plain)
                    .disabled(existingShop != nil || searchModel.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(14)
                .background(.white.opacity(0.76), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(canSave ? Color.clear : theme.color.opacity(0.22), lineWidth: 1)
                }

                if !searchModel.results.isEmpty && existingShop == nil {
                    placeResultsList
                }

                selectedPlaceSummary
                selectedPlaceMap
            }
        }
    }

    private var placeResultsList: some View {
        VStack(spacing: 8) {
            ForEach(searchModel.results) { place in
                Button {
                    selectPlace(place)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "mappin")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(theme.color)
                            .frame(width: 28, height: 28)
                            .background(theme.color.opacity(0.10), in: Circle())

                        VStack(alignment: .leading, spacing: 4) {
                            Text(place.name)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Color.mealoryInk)
                                .lineLimit(1)

                            if !place.address.isEmpty {
                                Text(place.address)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(.black.opacity(0.45))
                                    .lineLimit(2)
                            }
                        }

                        Spacer()
                    }
                    .padding(12)
                    .background(.white.opacity(0.66), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private var selectedPlaceSummary: some View {
        if let existingShop {
            placeSummary(name: existingShop.name, address: existingShop.address)
        } else if let selectedPlace = searchModel.selectedPlace {
            placeSummary(name: selectedPlace.name, address: selectedPlace.address)
        }
    }

    private func placeSummary(name: String, address: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "heart.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(theme.color, in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.mealoryInk)
                    .lineLimit(1)

                if !address.isEmpty {
                    Text(address)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.black.opacity(0.48))
                        .lineLimit(2)
                }
            }

            Spacer()
        }
        .padding(14)
        .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    @ViewBuilder
    private var selectedPlaceMap: some View {
        if let existingShop {
            MemoryLocationPreviewMap(
                placeName: existingShop.name,
                coordinate: CLLocationCoordinate2D(latitude: existingShop.latitude, longitude: existingShop.longitude),
                cameraPosition: $cameraPosition,
                tint: theme.color
            )
        } else if let selectedPlace = searchModel.selectedPlace {
            MemoryLocationPreviewMap(
                placeName: selectedPlace.name,
                coordinate: selectedPlace.coordinate,
                cameraPosition: $cameraPosition,
                tint: theme.color
            )
        }
    }

    private var dateSection: some View {
        inputSection("日付") {
            DatePicker("", selection: $viewModel.date, displayedComponents: [.date, .hourAndMinute])
                .datePickerStyle(.compact)
                .labelsHidden()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(.white.opacity(0.76), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private var moodSection: some View {
        inputSection("気分タグ") {
            MoodTagPickerView(
                tags: viewModel.moodTags,
                selection: $viewModel.selectedMoodTags,
                tint: theme.color
            )
        }
    }

    private var ratingSection: some View {
        inputSection("星評価") {
            StarRatingView(rating: $viewModel.rating, tint: theme.color)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
        }
    }

    private var memoSection: some View {
        inputSection("メモ") {
            ZStack(alignment: .topLeading) {
                if viewModel.memo.isEmpty {
                    Text("その時の思い出をメモ...")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.black.opacity(0.34))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 18)
                }

                TextEditor(text: $viewModel.memo)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.mealoryInk)
                    .scrollContentBackground(.hidden)
                    .padding(12)
                    .frame(minHeight: 132)
                    .background(.clear)
            }
            .background(.white.opacity(0.76), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var saveButton: some View {
        Button("記録する") {
            if viewModel.save(
                album: album,
                existingShop: existingShop,
                selectedPlace: searchModel.selectedPlace,
                photoData: photoData,
                modelContext: modelContext
            ) {
                dismiss()
            }
        }
        .buttonStyle(PrimaryButtonStyle(disabled: !canSave))
        .disabled(!canSave)
    }

    private func selectPlace(_ place: PlaceSearchResult) {
        searchModel.select(place)
        viewModel.shopName = place.name
        cameraPosition = .region(MKCoordinateRegion(
            center: place.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
        ))
    }

    private func prepareExistingShopIfNeeded() {
        guard let existingShop else { return }
        searchModel.query = existingShop.name
        viewModel.shopName = existingShop.name
        cameraPosition = .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: existingShop.latitude, longitude: existingShop.longitude),
            span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
        ))
    }

    private func loadSelectedPhoto() async {
        guard let selectedPhotoItem else { return }
        photoData = try? await selectedPhotoItem.loadTransferable(type: Data.self)
    }

    private func inputSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionLabel(title: title)
            content()
        }
    }
}

private extension MKCoordinateRegion {
    static let mealoryAddMemoryDefault = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 35.681236, longitude: 139.767125),
        span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
    )
}

#if DEBUG
#Preview("Add Memory") {
    AddMemoryPreviewSupport.makeView()
}

@MainActor
private enum AddMemoryPreviewSupport {
    static func makeView() -> AnyView {
        do {
            let container = try makeContainer()
            let album = PartnerAlbum(name: "Kaede", intro: "夜カフェの記録", themeColorName: "red")
            container.mainContext.insert(album)
            return AnyView(
                NavigationStack {
                    AddMemoryView(album: album)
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
            "AddMemoryPreview",
            schema: schema,
            isStoredInMemoryOnly: true,
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
#endif
