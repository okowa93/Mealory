import MapKit
import SwiftData
import SwiftUI

struct MemoriesMapView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \PartnerAlbum.createdAt, order: .reverse)
    private var albums: [PartnerAlbum]

    @State private var selectedShop: ShopMemory?
    @State private var cameraPosition: MapCameraPosition = .region(.mealoryDefaultMap)

    private var shops: [ShopMemory] {
        albums.flatMap(\.shops).filter { $0.latitude != 0 && $0.longitude != 0 }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            MealoryBackground()

            Map(position: $cameraPosition) {
                ForEach(shops) { shop in
                    Annotation(shop.name, coordinate: CLLocationCoordinate2D(latitude: shop.latitude, longitude: shop.longitude)) {
                        Button {
                            selectedShop = shop
                        } label: {
                            MapHeartPin(shop: shop, isSelected: selectedShop?.id == shop.id)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .ignoresSafeArea()

            VStack(spacing: 14) {
                topBar
                filterChips
                Spacer()
                selectedShopCard
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if let first = shops.first {
                cameraPosition = .region(MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: first.latitude, longitude: first.longitude),
                    span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
                ))
                selectedShop = first
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.mealoryInk)
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.74), in: Circle())
            }

            Spacer()

            Text("思い出MAP")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.mealoryInk)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.white.opacity(0.74), in: Capsule())

            Spacer()

            Color.clear
                .frame(width: 42, height: 42)
        }
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(["すべて", "カフェ", "ごはん", "居酒屋", "スイーツ"], id: \.self) { label in
                    HStack(spacing: 4) {
                        Image(systemName: label == "すべて" ? "heart" : "mappin")
                            .font(.system(size: 10, weight: .bold))
                        Text(label)
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color.mealoryInk.opacity(0.72))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(.white.opacity(0.76), in: Capsule())
                }
            }
        }
    }

    @ViewBuilder
    private var selectedShopCard: some View {
        if let selectedShop {
            NavigationLink {
                ShopDetailView(shopMemory: selectedShop)
            } label: {
                HStack(spacing: 14) {
                    RoundedPhotoView(data: selectedShop.photoData, width: 68, height: 68, cornerRadius: 13)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(selectedShop.name)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color.mealoryInk)
                            .lineLimit(1)

                        Text("\(selectedShop.status.rawValue) / \(selectedShop.visitCount)回訪問 / \(selectedShop.progressPercent)%")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.black.opacity(0.55))
                    }

                    Spacer()

                    Image(systemName: "heart")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(Color.mealoryRed)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.black.opacity(0.38))
                }
                .padding(14)
                .mealoryCard(cornerRadius: 20)
            }
            .buttonStyle(.plain)
        } else if shops.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "map")
                    .font(.system(size: 26, weight: .light))
                    .foregroundStyle(Color.mealoryRed.opacity(0.74))

                Text("まだ地図に表示できる思い出がありません")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.mealoryInk)
            }
            .frame(maxWidth: .infinity)
            .padding(22)
            .mealoryCard(cornerRadius: 20)
        }
    }
}

private struct MapHeartPin: View {
    let shop: ShopMemory
    let isSelected: Bool

    private var size: CGFloat {
        if isSelected { return 54 }
        return 34 + CGFloat(shop.progress) * 12
    }

    private var opacity: Double {
        max(0.42, 0.52 + shop.progress * 0.48)
    }

    var body: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: isSelected ? 26 : 17 + shop.progress * 5, weight: .bold))
            .foregroundStyle(.white.opacity(opacity))
            .frame(width: size, height: size)
            .background(Color.mealoryRed.opacity(opacity), in: Circle())
            .overlay {
                Circle()
                    .stroke(.white.opacity(0.72), lineWidth: 1)
            }
            .shadow(
                color: Color.mealoryRed.opacity(shop.progress > 0.68 || isSelected ? 0.48 : 0.18),
                radius: isSelected ? 22 : 8 + shop.progress * 12,
                x: 0,
                y: 8
            )
    }
}

private extension MKCoordinateRegion {
    static let mealoryDefaultMap = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 35.681236, longitude: 139.767125),
        span: MKCoordinateSpan(latitudeDelta: 0.10, longitudeDelta: 0.10)
    )
}
