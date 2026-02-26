import Foundation

struct User: Identifiable, Equatable, Hashable {
    let id: String
    var name: String
    var email: String
    var defaultCurrency: String
}

struct Participant: Identifiable, Equatable, Hashable {
    let id: String
    var name: String
    var email: String
    var role: ParticipantRole
}

enum ParticipantRole: String, Codable {
    case owner
    case member
}

struct Trip: Identifiable, Equatable, Hashable {
    let id: String
    var name: String
    var description: String
    var startDate: Date
    var endDate: Date
    var baseCurrency: String
    var participants: [Participant]
    var totalSpent: Double
}

struct Expense: Identifiable, Equatable, Hashable {
    let id: String
    var tripId: String
    var title: String
    var amount: Double
    var currencyCode: String
    var exchangeRateToBase: Double?
    var date: Date
    var category: ExpenseCategory
    var paidBy: Participant
    var split: Split
}

enum ExpenseCategory: String, CaseIterable, Identifiable {
    case lodging
    case transport
    case food
    case activities
    case other

    var id: String { rawValue }

    var label: String {
        switch self {
        case .lodging: return "Lodging"
        case .transport: return "Transport"
        case .food: return "Food"
        case .activities: return "Activities"
        case .other: return "Other"
        }
    }
}

struct Split: Equatable, Hashable {
    var type: SplitType
    var entries: [SplitEntry]
}

enum SplitType: String, CaseIterable, Identifiable {
    case equal
    case custom
    case percent

    var id: String { rawValue }

    var label: String {
        switch self {
        case .equal: return "Equal"
        case .custom: return "Custom"
        case .percent: return "Percent"
        }
    }
}

struct SplitEntry: Equatable, Identifiable, Hashable {
    let id: String
    var participantId: String
    var value: Double
}
