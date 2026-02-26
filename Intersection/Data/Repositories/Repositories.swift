import Foundation

protocol AuthRepositoryProtocol {
    func login(email: String, password: String) async throws -> User
    func signup(name: String, email: String, password: String) async throws -> User
}

protocol TripRepositoryProtocol {
    func trips() async throws -> [Trip]
    func trip(id: String) async throws -> Trip
    func createTrip(_ trip: Trip) async throws
    func deleteTrip(id: String) async throws
}

protocol ExpenseRepositoryProtocol {
    func expenses(tripId: String?) async throws -> [Expense]
    func createExpense(_ expense: Expense) async throws
}

protocol CurrencyRepositoryProtocol {
    func exchangeRate(base: String, symbols: [String]) async throws -> [String: Double]
}

final class MockAuthRepository: AuthRepositoryProtocol {
    func login(email: String, password: String) async throws -> User {
        User(id: UUID().uuidString, name: "Traveler", email: email, defaultCurrency: "")
    }

    func signup(name: String, email: String, password: String) async throws -> User {
        User(id: UUID().uuidString, name: name, email: email, defaultCurrency: "")
    }
}

final class MockTripRepository: TripRepositoryProtocol {
    static var tripsStore: [Trip] = MockData.trips

    func trips() async throws -> [Trip] {
        Self.tripsStore
    }

    func trip(id: String) async throws -> Trip {
        Self.tripsStore.first { $0.id == id } ?? Self.tripsStore[0]
    }

    func createTrip(_ trip: Trip) async throws {
        Self.tripsStore.append(trip)
    }

    func deleteTrip(id: String) async throws {
        Self.tripsStore.removeAll { $0.id == id }
        MockExpenseRepository.expensesStore.removeAll { $0.tripId == id }
    }
}

final class MockExpenseRepository: ExpenseRepositoryProtocol {
    static var expensesStore: [Expense] = MockData.expenses

    func expenses(tripId: String?) async throws -> [Expense] {
        guard let tripId else { return Self.expensesStore }
        return Self.expensesStore.filter { $0.tripId == tripId }
    }

    func createExpense(_ expense: Expense) async throws {
        Self.expensesStore.append(expense)
        if let index = MockTripRepository.tripsStore.firstIndex(where: { $0.id == expense.tripId }) {
            let total = Self.expensesStore
                .filter { $0.tripId == expense.tripId }
                .map { $0.amount }
                .reduce(0, +)
            MockTripRepository.tripsStore[index].totalSpent = total
        }
    }
}

final class MockCurrencyRepository: CurrencyRepositoryProtocol {
    func exchangeRate(base: String, symbols: [String]) async throws -> [String : Double] {
        var rates: [String: Double] = [:]
        for symbol in symbols {
            rates[symbol] = 1.1
        }
        return rates
    }
}

enum MockData {
    static let participants: [Participant] = [
        Participant(id: "p1", name: "Alex", email: "alex@mail.com", role: .owner),
        Participant(id: "p2", name: "Jamie", email: "jamie@mail.com", role: .member),
        Participant(id: "p3", name: "Riley", email: "riley@mail.com", role: .member)
    ]

    static let trips: [Trip] = []
    static let expenses: [Expense] = []
}
