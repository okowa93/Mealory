import MapKit
import SwiftUI

struct MemoryLocationPreviewMap: View {
    let placeName: String
    let coordinate: CLLocationCoordinate2D
    @Binding var cameraPosition: MapCameraPosition
    var tint: Color = .mealoryRed

    var body: some View {
        Map(position: $cameraPosition) {
            Annotation(placeName, coordinate: coordinate) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(tint, in: Circle())
                    .overlay {
                        Circle()
                            .stroke(.white.opacity(0.8), lineWidth: 1)
                    }
                    .shadow(color: tint.opacity(0.34), radius: 10, x: 0, y: 5)
            }
        }
        .frame(height: 136)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

#if DEBUG
#Preview("Memory Location Map") {
    @Previewable @State var cameraPosition: MapCameraPosition = .region(MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 35.681236, longitude: 139.767125),
        span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
    ))

    MemoryLocationPreviewMap(
        placeName: "カフェ・ミモザ",
        coordinate: CLLocationCoordinate2D(latitude: 35.681236, longitude: 139.767125),
        cameraPosition: $cameraPosition,
        tint: .mealoryRed
    )
    .padding(24)
    .background(MealoryBackground())
}
#endif
