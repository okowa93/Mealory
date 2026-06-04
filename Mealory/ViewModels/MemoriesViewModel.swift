import Combine
import Foundation
import SwiftUI

struct AlbumCardPresentation: Identifiable {
    let id: UUID
    let name: String
    let iconData: Data?
    let theme: MealoryTheme
    let memoryCountText: String
    let latestShopText: String
    let heartProgress: Double
    let heartCaption: String
}

@MainActor
final class MemoriesViewModel: ObservableObject {
    func visibleAlbums(from albums: [PartnerAlbum]) -> [PartnerAlbum] {
        albums.sorted { lhs, rhs in
            activityDate(for: lhs) > activityDate(for: rhs)
        }
    }

    func presentation(for album: PartnerAlbum) -> AlbumCardPresentation {
        let latestShopName = album.latestShop?.name
        let memoryCount = album.memoryCount
        let progress = heartProgress(for: album)

        return AlbumCardPresentation(
            id: album.id,
            name: album.name,
            iconData: album.iconData,
            theme: .from(album.themeColorName),
            memoryCountText: "思い出 \(memoryCount)",
            latestShopText: latestShopName.map { "最近 \($0)" } ?? "最近のお店はまだありません",
            heartProgress: progress,
            heartCaption: album.stapleCount > 0 ? "定番 \(album.stapleCount)ヶ所" : "育て中"
        )
    }

    private func activityDate(for album: PartnerAlbum) -> Date {
        album.latestShop?.lastVisitedAt ?? album.latestShop?.updatedAt ?? album.createdAt
    }

    private func heartProgress(for album: PartnerAlbum) -> Double {
        guard album.memoryCount > 0 else { return 0.08 }
        let targetMemories = max(album.shops.count * 3, 3)
        return min(Double(album.memoryCount) / Double(targetMemories), 1.0)
    }
}
