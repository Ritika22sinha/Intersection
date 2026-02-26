import Foundation
import Observation

@Observable
final class TripsViewModel {
    private let repository: TripRepositoryProtocol
    var trips: [Trip] = []
    var isLoading = false

    init(repository: TripRepositoryProtocol) {
        self.repository = repository
        Task { await load() }
    }

    @MainActor
    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            trips = try await repository.trips()
        } catch {
            trips = []
        }
    }

    @MainActor
    func createTrip(name: String, description: String, startDate: Date, endDate: Date, baseCurrency: String, participants: [Participant]) async {
        let trip = Trip(
            id: UUID().uuidString,
            name: name,
            description: description,
            startDate: startDate,
            endDate: endDate,
            baseCurrency: baseCurrency,
            participants: participants,
            totalSpent: 0
        )
        do {
            try await repository.createTrip(trip)
            trips = (try? await repository.trips()) ?? trips
        } catch {
            trips.append(trip)
        }
    }

    @MainActor
    func deleteTrip(id: String) async {
        do {
            try await repository.deleteTrip(id: id)
            trips = (try? await repository.trips()) ?? trips
        } catch {
            trips.removeAll { $0.id == id }
        }
    }
}
