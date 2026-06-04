import SwiftData
import SwiftUI

@main
struct MealoryApp: App {
    private let modelContainerResult = MealoryModelContainerFactory.make()

    var body: some Scene {
        WindowGroup {
            switch modelContainerResult {
            case .success(let modelContainer):
                MemoriesView()
                    .modelContainer(modelContainer)
            case .failure(let error):
                SwiftDataStartupErrorView(error: error)
            }
        }
    }
}

enum MealoryModelContainerFactory {
    static let schema = Schema([
        PartnerAlbum.self,
        ShopMemory.self,
        Memory.self
    ])

    static func make() -> Result<ModelContainer, Error> {
        print("Mealory SwiftData schema: PartnerAlbum, ShopMemory, Memory")

        do {
            let container = try makePersistentContainer()
            print("Mealory SwiftData: persistent ModelContainer ready at \(persistentStoreURLDescription())")
            return .success(container)
        } catch {
            print("Mealory SwiftData: persistent ModelContainer failed.")
            log(error, prefix: "Mealory SwiftData error")

            do {
                try resetPersistentStores()
                let container = try makePersistentContainer()
                print("Mealory SwiftData: recreated persistent store after reset.")
                return .success(container)
            } catch {
                print("Mealory SwiftData: reset and persistent retry failed.")
                log(error, prefix: "Mealory SwiftData retry error")

                do {
                    let fallback = try makeInMemoryContainer()
                    print("Mealory SwiftData: using in-memory fallback store.")
                    return .success(fallback)
                } catch {
                    print("Mealory SwiftData: in-memory fallback failed.")
                    log(error, prefix: "Mealory SwiftData fallback error")
                    return .failure(error)
                }
            }
        }
    }

    private static func makePersistentContainer() throws -> ModelContainer {
        let configuration = ModelConfiguration(
            "Mealory",
            schema: schema,
            url: try persistentStoreURL(),
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    private static func makeInMemoryContainer() throws -> ModelContainer {
        let configuration = ModelConfiguration(
            "MealoryInMemory",
            schema: schema,
            isStoredInMemoryOnly: true,
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    private static func persistentStoreURL() throws -> URL {
        let applicationSupportURL = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let directoryURL = applicationSupportURL.appendingPathComponent("Mealory", isDirectory: true)
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        return directoryURL.appendingPathComponent("Mealory.store")
    }

    private static func persistentStoreURLDescription() -> String {
        (try? persistentStoreURL().path) ?? "unknown store URL"
    }

    private static func resetPersistentStores() throws {
        let fileManager = FileManager.default
        let storeURL = try persistentStoreURL()
        let applicationSupportURL = storeURL.deletingLastPathComponent().deletingLastPathComponent()
        let mealoryDirectoryURL = storeURL.deletingLastPathComponent()
        let legacyStoreURLs = [
            applicationSupportURL.appendingPathComponent("default.store"),
            applicationSupportURL.appendingPathComponent("default.sqlite"),
            applicationSupportURL.appendingPathComponent("Mealory.store"),
            applicationSupportURL.appendingPathComponent("Mealory.sqlite")
        ]

        let staleStoreURLs = [storeURL] + legacyStoreURLs
        for url in staleStoreURLs.flatMap(storeFileCandidates(for:)) {
            guard fileManager.fileExists(atPath: url.path) else { continue }
            try fileManager.removeItem(at: url)
            print("Mealory SwiftData: removed stale store file \(url.lastPathComponent)")
        }

        if fileManager.fileExists(atPath: mealoryDirectoryURL.path) {
            try fileManager.removeItem(at: mealoryDirectoryURL)
            print("Mealory SwiftData: removed stale Mealory store directory.")
        }
    }

    private nonisolated static func storeFileCandidates(for url: URL) -> [URL] {
        let path = url.path
        return [
            url,
            URL(fileURLWithPath: path + "-shm"),
            URL(fileURLWithPath: path + "-wal"),
            URL(fileURLWithPath: path + ".shm"),
            URL(fileURLWithPath: path + ".wal")
        ]
    }

    private static func log(_ error: Error, prefix: String) {
        let nsError = error as NSError
        print("\(prefix): \(nsError.localizedDescription)")
        print("\(prefix) domain: \(nsError.domain), code: \(nsError.code)")
        if !nsError.userInfo.isEmpty {
            print("\(prefix) userInfo: \(nsError.userInfo)")
        }
    }
}

private struct SwiftDataStartupErrorView: View {
    let error: Error

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(Color.mealoryRed)

            Text("Mealoryを起動できませんでした")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.mealoryInk)

            Text(error.localizedDescription)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.black.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(MealoryBackground())
    }
}
