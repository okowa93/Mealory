import Combine
import Foundation
import MapKit
import SwiftData

@MainActor
final class AddMemoryViewModel: ObservableObject {
    @Published var shopName: String
    @Published var date: Date
    @Published var memo: String
    @Published var selectedMoodTags: Set<String>
    @Published var rating: Int
    @Published var saveErrorMessage: String?

    let moodTags = [
        "楽しかった",
        "落ち着いた",
        "特別",
        "また行きたい",
        "定番にしたい"
    ]

    init(existingShop: ShopMemory? = nil) {
        shopName = existingShop?.name ?? ""
        date = .now
        memo = ""
        selectedMoodTags = []
        rating = 0
    }

    func canSave(existingShop: ShopMemory?, selectedPlace: PlaceSearchResult?) -> Bool {
        existingShop != nil || selectedPlace != nil
    }

    var trimmedShopName: String {
        shopName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func toggleMoodTag(_ tag: String) {
        if selectedMoodTags.contains(tag) {
            selectedMoodTags.remove(tag)
        } else {
            selectedMoodTags.insert(tag)
        }
    }

    func save(
        album: PartnerAlbum,
        existingShop: ShopMemory?,
        selectedPlace: PlaceSearchResult?,
        photoData: Data?,
        modelContext: ModelContext
    ) -> Bool {
        saveErrorMessage = nil

        guard existingShop != nil || selectedPlace != nil else {
            saveErrorMessage = "候補からお店を選択してください。"
            return false
        }

        let targetShop: ShopMemory
        let didCreateShop: Bool
        let placeName = existingShop?.name ?? selectedPlace?.name ?? trimmedShopName
        let address = selectedPlace?.address ?? existingShop?.address ?? ""
        let latitude = selectedPlace?.coordinate.latitude ?? existingShop?.latitude ?? 35.681236
        let longitude = selectedPlace?.coordinate.longitude ?? existingShop?.longitude ?? 139.767125

        if let existingShop {
            targetShop = existingShop
            didCreateShop = false
        } else if let foundShop = findExistingShop(in: album, named: placeName) {
            targetShop = foundShop
            didCreateShop = false
        } else {
            targetShop = ShopMemory(
                name: placeName,
                address: address,
                category: "お店",
                latitude: latitude,
                longitude: longitude,
                photoData: photoData,
                album: album
            )
            modelContext.insert(targetShop)
            if !album.shops.contains(where: { $0.id == targetShop.id }) {
                album.shops.append(targetShop)
            }
            didCreateShop = true
        }

        let previousPhotoData = targetShop.photoData
        let previousStatusRawValue = targetShop.statusRawValue
        let previousUpdatedAt = targetShop.updatedAt
        let previousAddress = targetShop.address
        let previousLatitude = targetShop.latitude
        let previousLongitude = targetShop.longitude

        if selectedPlace != nil {
            targetShop.address = address
            targetShop.latitude = latitude
            targetShop.longitude = longitude
        }

        let memory = Memory(
            note: composedNote(),
            date: date,
            photoData: photoData,
            placeName: targetShop.name,
            latitude: latitude,
            longitude: longitude,
            shop: targetShop
        )

        if targetShop.photoData == nil {
            targetShop.photoData = photoData
        }

        modelContext.insert(memory)
        if !targetShop.memories.contains(where: { $0.id == memory.id }) {
            targetShop.memories.append(memory)
        }
        targetShop.refreshStatus()

        do {
            try modelContext.save()
            return true
        } catch {
            targetShop.memories.removeAll { $0.id == memory.id }
            modelContext.delete(memory)

            if didCreateShop {
                album.shops.removeAll { $0.id == targetShop.id }
                modelContext.delete(targetShop)
            } else {
                targetShop.photoData = previousPhotoData
                targetShop.statusRawValue = previousStatusRawValue
                targetShop.updatedAt = previousUpdatedAt
                targetShop.address = previousAddress
                targetShop.latitude = previousLatitude
                targetShop.longitude = previousLongitude
            }

            saveErrorMessage = "思い出の保存に失敗しました。もう一度お試しください。"
            print("Mealory AddMemoryView save failed: \(error)")
            return false
        }
    }

    private func findExistingShop(in album: PartnerAlbum, named name: String) -> ShopMemory? {
        let normalizedName = normalizedShopName(name)
        return album.shops.first { shop in
            normalizedShopName(shop.name) == normalizedName
        }
    }

    private func normalizedShopName(_ name: String) -> String {
        name
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: .current)
    }

    private func composedNote() -> String {
        var lines: [String] = []
        if rating > 0 {
            lines.append("星評価: \(rating)/5")
        }
        if !selectedMoodTags.isEmpty {
            lines.append("気分: \(selectedMoodTags.sorted().joined(separator: "、"))")
        }

        let trimmedMemo = memo.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedMemo.isEmpty {
            if !lines.isEmpty {
                lines.append("")
            }
            lines.append(trimmedMemo)
        }

        return lines.joined(separator: "\n")
    }
}
