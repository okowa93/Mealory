import Foundation
import SwiftData

enum ShopMemoryStatus: String, CaseIterable, Codable, Identifiable {
    case firstTime = "はじめまして"
    case familiar = "よく行く"
    case staple = "定番"
    case memorable = "思い出の場所"

    var id: String { rawValue }

    static func status(for visitCount: Int) -> ShopMemoryStatus {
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
}

@Model
final class PartnerAlbum {
    @Attribute(.unique) var id: UUID
    var name: String
    var intro: String
    var themeColorName: String
    @Attribute(.externalStorage) var iconData: Data?
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \ShopMemory.album)
    var shops: [ShopMemory]

    init(
        id: UUID = UUID(),
        name: String,
        intro: String = "",
        themeColorName: String = "red",
        iconData: Data? = nil,
        createdAt: Date = .now,
        shops: [ShopMemory] = []
    ) {
        self.id = id
        self.name = name
        self.intro = intro
        self.themeColorName = themeColorName
        self.iconData = iconData
        self.createdAt = createdAt
        self.shops = shops
    }

    var stapleCount: Int {
        shops.filter { $0.status == .staple || $0.status == .memorable }.count
    }

    var memoryCount: Int {
        shops.reduce(0) { $0 + $1.memories.count }
    }

    var latestShop: ShopMemory? {
        shops.max { lhs, rhs in
            (lhs.lastVisitedAt ?? lhs.updatedAt) < (rhs.lastVisitedAt ?? rhs.updatedAt)
        }
    }
}

@Model
final class ShopMemory {
    @Attribute(.unique) var id: UUID
    var name: String
    var address: String
    var category: String
    var memo: String?
    var latitude: Double
    var longitude: Double
    var statusRawValue: String
    @Attribute(.externalStorage) var photoData: Data?
    var createdAt: Date
    var updatedAt: Date
    var album: PartnerAlbum?

    @Relationship(deleteRule: .cascade, inverse: \Memory.shop)
    var memories: [Memory]

    init(
        id: UUID = UUID(),
        name: String,
        address: String = "",
        category: String = "お店",
        memo: String? = nil,
        latitude: Double = 35.681236,
        longitude: Double = 139.767125,
        statusRawValue: String = ShopMemoryStatus.firstTime.rawValue,
        photoData: Data? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        album: PartnerAlbum? = nil,
        memories: [Memory] = []
    ) {
        self.id = id
        self.name = name
        self.address = address
        self.category = category
        self.memo = memo
        self.latitude = latitude
        self.longitude = longitude
        self.statusRawValue = statusRawValue
        self.photoData = photoData
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.album = album
        self.memories = memories
    }

    var status: ShopMemoryStatus {
        ShopMemoryStatus(rawValue: statusRawValue) ?? .status(for: memories.count)
    }

    var visitCount: Int {
        memories.count
    }

    var lastVisitedAt: Date? {
        memories.map(\.date).max()
    }

    var progress: Double {
        Self.progress(for: visitCount)
    }

    var progressPercent: Int {
        Int((progress * 100).rounded())
    }

    var visitsUntilStaple: Int {
        max(0, 3 - visitCount)
    }

    func refreshStatus() {
        statusRawValue = ShopMemoryStatus.status(for: visitCount).rawValue
        updatedAt = .now
    }

    static func progress(for visitCount: Int) -> Double {
        switch visitCount {
        case ...0:
            return 0
        case 1:
            return 0.18
        case 2:
            return 0.42
        case 3:
            return 0.68
        case 4:
            return 0.86
        default:
            return 1.0
        }
    }
}

@Model
final class Memory {
    @Attribute(.unique) var id: UUID
    var note: String
    var date: Date
    @Attribute(.externalStorage) var photoData: Data?
    var placeName: String
    var latitude: Double
    var longitude: Double
    var createdAt: Date
    var shop: ShopMemory?

    init(
        id: UUID = UUID(),
        note: String = "",
        date: Date = .now,
        photoData: Data? = nil,
        placeName: String,
        latitude: Double,
        longitude: Double,
        createdAt: Date = .now,
        shop: ShopMemory? = nil
    ) {
        self.id = id
        self.note = note
        self.date = date
        self.photoData = photoData
        self.placeName = placeName
        self.latitude = latitude
        self.longitude = longitude
        self.createdAt = createdAt
        self.shop = shop
    }
}
