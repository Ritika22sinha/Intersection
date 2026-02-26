import Foundation
import Observation

@Observable
final class TripDetailViewModel {
    private let tripRepository: TripRepositoryProtocol
    private let expenseRepository: ExpenseRepositoryProtocol

    var trip: Trip? = nil
    var expenses: [Expense] = []

    init(tripRepository: TripRepositoryProtocol, expenseRepository: ExpenseRepositoryProtocol) {
        self.tripRepository = tripRepository
        self.expenseRepository = expenseRepository
    }

    @MainActor
    func load(tripId: String) {
        Task {
            let trip = try? await tripRepository.trip(id: tripId)
            let expenses = try? await expenseRepository.expenses(tripId: tripId)
            self.expenses = expenses ?? []
            if var trip {
                trip.totalSpent = self.expenses.map { $0.amount }.reduce(0, +)
                self.trip = trip
            } else {
                self.trip = nil
            }
        }
    }
}
