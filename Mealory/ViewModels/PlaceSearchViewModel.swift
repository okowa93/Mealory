import Combine
import Foundation
import MapKit

@MainActor
final class PlaceSearchViewModel: ObservableObject {
    @Published var query = ""
    @Published var results: [PlaceSearchResult] = []
    @Published var selectedPlace: PlaceSearchResult?
    @Published var isSearching = false

    private var searchTask: Task<Void, Never>?

    private let defaultRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 35.681236, longitude: 139.767125),
        span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
    )

    func scheduleSearch() {
        searchTask?.cancel()

        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if let selectedPlace, selectedPlace.name != trimmedQuery {
            self.selectedPlace = nil
        }

        guard !trimmedQuery.isEmpty else {
            results = []
            selectedPlace = nil
            isSearching = false
            return
        }

        if selectedPlace?.name == trimmedQuery {
            results = []
            isSearching = false
            return
        }

        searchTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 450_000_000)
            guard !Task.isCancelled else { return }
            await self?.search()
        }
    }

    func searchImmediately() async {
        searchTask?.cancel()
        await search()
    }

    func search() async {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            results = []
            selectedPlace = nil
            return
        }

        if selectedPlace?.name == trimmedQuery {
            results = []
            return
        }

        isSearching = true
        defer { isSearching = false }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = trimmedQuery
        request.resultTypes = .pointOfInterest
        request.region = defaultRegion

        do {
            let response = try await MKLocalSearch(request: request).start()
            results = response.mapItems.prefix(8).map { item in
                PlaceSearchResult(
                    name: item.name ?? trimmedQuery,
                    address: item.placemark.title ?? "",
                    coordinate: item.placemark.coordinate
                )
            }
        } catch {
            results = []
            print("Mealory place search failed: \(error)")
        }
    }

    func select(_ place: PlaceSearchResult) {
        selectedPlace = place
        query = place.name
        results = []
        isSearching = false
    }
}
