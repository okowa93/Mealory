import MapKit
import SwiftUI

struct ShopMapPreviewView: View {
    let shopName: String
    let address: String
    let coordinate: CLLocationCoordinate2D
    var tint: Color = .mealoryRed

    @State private var cameraPosition: MapCameraPosition

    init(shopName: String, address: String, coordinate: CLLocationCoordinate2D, tint: Color = .mealoryRed) {
        self.shopName = shopName
        self.address = address
        self.coordinate = coordinate
        self.tint = tint
        _cameraPosition = State(initialValue: .region(MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
        )))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionLabel(title: "場所")

            Map(position: $cameraPosition) {
                Annotation(shopName, coordinate: coordinate) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(tint, in: Circle())
                        .overlay {
                            Circle()
                                .stroke(.white.opacity(0.82), lineWidth: 1)
                        }
                        .shadow(color: tint.opacity(0.34), radius: 12, x: 0, y: 6)
                }
            }
            .frame(height: 148)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            if !address.isEmpty {
                Text(address)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.black.opacity(0.48))
                    .lineLimit(2)
            }
        }
    }
}

#if DEBUG
#Preview("Shop Map Preview") {
    ShopMapPreviewView(
        shopName: "カフェ・ミモザ",
        address: "東京都千代田区丸の内",
        coordinate: CLLocationCoordinate2D(latitude: 35.681236, longitude: 139.767125),
        tint: .mealoryRed
    )
    .padding(24)
    .background(MealoryBackground())
}
#endif
