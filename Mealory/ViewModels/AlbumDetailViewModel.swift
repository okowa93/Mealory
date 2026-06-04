import Combine
import Foundation
import SwiftUI

struct ShopMemoryCardPresentation: Identifiable {
    let id: UUID
    let name: String
    let photoData: Data?
    let visitCountText: String
    let latestVisitText: String
    let progress: Double
    let progressText: String
    let statusText: String
    let isMemorable: Bool
    let theme: MealoryTheme
}

@MainActor
final class AlbumDetailViewModel: ObservableObject {
    func sortedShops(from album: PartnerAlbum) -> [ShopMemory] {
        album.shops.sorted { lhs, rhs in
            latestActivityDate(for: lhs) > latestActivityDate(for: rhs)
        }
    }

    func presentation(for shop: ShopMemory, theme: MealoryTheme) -> ShopMemoryCardPresentation {
        let visitCount = shop.visitCount
        let progress = progress(for: visitCount)
        let status = status(for: visitCount)

        return ShopMemoryCardPresentation(
            id: shop.id,
            name: shop.name,
            photoData: shop.photoData,
            visitCountText: "\(visitCount)回訪問",
            latestVisitText: latestVisitText(for: shop.lastVisitedAt),
            progress: progress,
            progressText: "\(Int((progress * 100).rounded()))%",
            statusText: status.rawValue,
            isMemorable: visitCount >= 4,
            theme: theme
        )
    }

    private func latestActivityDate(for shop: ShopMemory) -> Date {
        shop.lastVisitedAt ?? shop.updatedAt
    }

    private func latestVisitText(for date: Date?) -> String {
        guard let date else { return "まだ訪問記録がありません" }
        return Self.dateFormatter.string(from: date)
    }

    private func status(for visitCount: Int) -> ShopMemoryStatus {
        switch visitCount {
        case 0...1:
            return .firstTime
        case 2:
            return .familiar
        case 3:
            return .staple
        default:
            return .memorable
        }
    }

    private func progress(for visitCount: Int) -> Double {
        switch visitCount {
        case ...0:
            return 0
        case 1:
            return 0.25
        case 2:
            return 0.60
        default:
            return 1.0
        }
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter
    }()
}
