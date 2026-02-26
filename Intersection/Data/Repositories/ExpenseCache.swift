import Foundation

final class ExpenseCache {
    static let shared = ExpenseCache()
    private init() {}

    private var store: [String: Expense] = [:]

    func set(_ expenses: [Expense]) {
        var next: [String: Expense] = [:]
        for expense in expenses {
            next[expense.id] = expense
        }
        store = next
    }

    func get(_ id: String) -> Expense? {
        store[id]
    }
}
