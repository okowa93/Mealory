import Combine
import Foundation
import MapKit

struct ShopDetailPresentation {
    let name: String
    let address: String
    let category: String
    let memo: String
    let latestVisitText: String
    let progress: Double
    let progressText: String
    let statusText: String
    let visitCountText: String
    let milestoneText: String
    let coordinate: CLLocationCoordinate2D?
    let memoryItems: [MemoryTimelineItem]
    let photoItems: [MemoryPhotoItem]
}

struct MemoryTimelineItem: Identifiable {
    let id: UUID
    let dateText: String
    let memoText: String
    let moodTags: [String]
    let rating: Int
}

struct MemoryPhotoItem: Identifiable {
    let id: UUID
    let data: Data
    let dateText: String
}

@MainActor
final class ShopDetailViewModel: ObservableObject {
    func presentation(for shop: ShopMemory) -> ShopDetailPresentation {
        let memories = shop.memories.sorted { $0.date > $1.date }
        let visitCount = memories.count
        let progress = progress(for: visitCount)

        return ShopDetailPresentation(
            name: shop.name,
            address: shop.address,
            category: shop.category,
            memo: shop.memo?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            latestVisitText: latestVisitText(from: memories),
            progress: progress,
            progressText: "\(Int((progress * 100).rounded()))%",
            statusText: status(for: visitCount).rawValue,
            visitCountText: "\(visitCount)回訪問",
            milestoneText: milestoneText(for: visitCount),
            coordinate: coordinate(for: shop),
            memoryItems: memories.map(makeTimelineItem),
            photoItems: memories.compactMap(makePhotoItem)
        )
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

    private func milestoneText(for visitCount: Int) -> String {
        switch visitCount {
        case ...0:
            return "最初の思い出を待っています"
        case 1:
            return "あと2回で定番"
        case 2:
            return "あと1回で定番"
        default:
            return "定番のお店"
        }
    }

    private func latestVisitText(from memories: [Memory]) -> String {
        guard let latestDate = memories.map(\.date).max() else {
            return "まだ訪問記録がありません"
        }
        return Self.dateFormatter.string(from: latestDate)
    }

    private func coordinate(for shop: ShopMemory) -> CLLocationCoordinate2D? {
        guard shop.latitude.isFinite,
              shop.longitude.isFinite,
              abs(shop.latitude) <= 90,
              abs(shop.longitude) <= 180,
              !(shop.latitude == 0 && shop.longitude == 0) else {
            return nil
        }
        return CLLocationCoordinate2D(latitude: shop.latitude, longitude: shop.longitude)
    }

    private func makeTimelineItem(from memory: Memory) -> MemoryTimelineItem {
        let parsedNote = parseNote(memory.note)
        return MemoryTimelineItem(
            id: memory.id,
            dateText: Self.dateFormatter.string(from: memory.date),
            memoText: parsedNote.memo,
            moodTags: parsedNote.moodTags,
            rating: parsedNote.rating
        )
    }

    private func makePhotoItem(from memory: Memory) -> MemoryPhotoItem? {
        guard let data = memory.photoData else { return nil }
        return MemoryPhotoItem(
            id: memory.id,
            data: data,
            dateText: Self.dateFormatter.string(from: memory.date)
        )
    }

    private func parseNote(_ note: String) -> (memo: String, moodTags: [String], rating: Int) {
        var memoLines: [String] = []
        var moodTags: [String] = []
        var rating = 0

        for line in note.components(separatedBy: .newlines) {
            let trimmedLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmedLine.hasPrefix("星評価:") {
                let valueText = trimmedLine
                    .replacingOccurrences(of: "星評価:", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .components(separatedBy: "/")
                    .first ?? ""
                rating = Int(valueText) ?? 0
            } else if trimmedLine.hasPrefix("気分:") {
                let tagsText = trimmedLine
                    .replacingOccurrences(of: "気分:", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                moodTags = tagsText
                    .components(separatedBy: "、")
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
            } else {
                memoLines.append(line)
            }
        }

        let memo = memoLines
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return (memo, moodTags, rating)
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter
    }()
}
