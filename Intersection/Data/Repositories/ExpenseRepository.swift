import Foundation
import FirebaseFirestore

final class FirebaseExpenseRepository: ExpenseRepositoryProtocol {
    func expenses(tripId: String?) async throws -> [Expense] {
        guard let tripId else { return [] }
        let snap = try await FirebaseService.db.collection("trips").document(tripId).collection("expenses").getDocuments()
        return snap.documents.compactMap { doc in
            let data = doc.data()
            guard
                let title = data["title"] as? String,
                let amount = data["amount"] as? Double,
                let date = (data["date"] as? Timestamp)?.dateValue(),
                let categoryRaw = data["category"] as? String,
                let paidById = data["paidById"] as? String,
                let paidByName = data["paidByName"] as? String,
                let paidByEmail = data["paidByEmail"] as? String,
                let splitTypeRaw = data["splitType"] as? String
            else { return nil }

            let splitEntries = (data["splitEntries"] as? [[String: Any]] ?? []).compactMap { s -> SplitEntry? in
                guard let participantId = s["participantId"] as? String,
                      let value = s["value"] as? Double
                else { return nil }
                return SplitEntry(id: UUID().uuidString, participantId: participantId, value: value)
            }

            let paidBy = Participant(id: paidById, name: paidByName, email: paidByEmail, role: .member)
            let split = Split(type: SplitType(rawValue: splitTypeRaw) ?? .equal, entries: splitEntries)

            return Expense(
                id: doc.documentID,
                tripId: tripId,
                title: title,
                amount: amount,
                currencyCode: "",
                exchangeRateToBase: nil,
                date: date,
                category: ExpenseCategory(rawValue: categoryRaw) ?? .other,
                paidBy: paidBy,
                split: split
            )
        }
    }

    func createExpense(_ expense: Expense) async throws {
        let entries = expense.split.entries.map { [
            "participantId": $0.participantId,
            "value": $0.value
        ] }
        let data: [String: Any] = [
            "title": expense.title,
            "amount": expense.amount,
            "date": Timestamp(date: expense.date),
            "category": expense.category.rawValue,
            "paidById": expense.paidBy.id,
            "paidByName": expense.paidBy.name,
            "paidByEmail": expense.paidBy.email,
            "splitType": expense.split.type.rawValue,
            "splitEntries": entries
        ]
        _ = try await FirebaseService.db.collection("trips").document(expense.tripId).collection("expenses").addDocument(data: data)
    }
}
