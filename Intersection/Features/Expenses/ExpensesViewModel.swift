import Foundation
import Observation

@Observable
final class ExpensesViewModel {
    private let repository: ExpenseRepositoryProtocol
    var expenses: [Expense] = []
    var isLoading = false

    init(repository: ExpenseRepositoryProtocol) {
        self.repository = repository
    }

    @MainActor
    func loadAll(tripIds: [String]) async {
        isLoading = true
        defer { isLoading = false }
        var result: [Expense] = []
        for id in tripIds {
            if let items = try? await repository.expenses(tripId: id) {
                result.append(contentsOf: items)
            }
        }
        expenses = result.sorted { $0.date > $1.date }
        ExpenseCache.shared.set(expenses)
    }
}
