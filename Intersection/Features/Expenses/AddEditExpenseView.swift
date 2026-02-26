import SwiftUI
import Observation

struct AddEditExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    let tripId: String
    let participants: [Participant]
    var onSave: (() -> Void)? = nil

    @State private var title = ""
    @State private var amount = ""
    @State private var date = Date()
    @State private var category: ExpenseCategory = .food
    @State private var splitType: SplitType = .equal
    @State private var paidById: String = ""
    @State private var splitValues: [String: String] = [:]
    @State private var errorMessage: String? = nil

    private let repository: ExpenseRepositoryProtocol = FirebaseExpenseRepository()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.l) {
                    Text("Expense details")
                        .font(.dsHeadline())

                    InputField(title: "Title", placeholder: "Dinner", text: $title)
                    InputField(title: "Amount", placeholder: "0.00", text: $amount)

                    DatePicker("Date", selection: $date, displayedComponents: .date)
                        .font(.dsBody())

                    Picker("Category", selection: $category) {
                        ForEach(ExpenseCategory.allCases) { category in
                            Text(category.label).tag(category)
                        }
                    }
                    .pickerStyle(.menu)

                    Picker("Paid by", selection: $paidById) {
                        ForEach(participants) { person in
                            Text(person.name).tag(person.id)
                        }
                    }
                    .pickerStyle(.menu)

                    VStack(alignment: .leading, spacing: DS.Spacing.s) {
                        Text("Split")
                            .font(.dsCaption())
                            .foregroundStyle(DS.Colors.textSecondary)

                        Picker("Split Type", selection: $splitType) {
                            ForEach(SplitType.allCases) { type in
                                Text(type.label).tag(type)
                            }
                        }
                        .pickerStyle(.segmented)

                        ForEach(participants) { person in
                            HStack {
                                Text(person.name)
                                Spacer()
                                if splitType == .equal {
                                    let each = (Double(amount) ?? 0) / max(Double(participants.count), 1)
                                    Text(each.numberString())
                                        .foregroundStyle(DS.Colors.textSecondary)
                                } else {
                                    TextField(splitType == .percent ? "%" : "Amount", text: Binding(
                                        get: { splitValues[person.id, default: ""] },
                                        set: { splitValues[person.id] = $0 }
                                    ))
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 90)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.dsCaption())
                            .foregroundStyle(.red)
                    }

                    PrimaryButton(title: "Save Expense") {
                        Task { await saveExpense() }
                    }
                }
                .padding(DS.Spacing.l)
            }
            .background(DS.Colors.background)
            .navigationTitle("Add Expense")
            .toolbar {
                Button("Close") { dismiss() }
            }
            .onAppear {
                if paidById.isEmpty { paidById = participants.first?.id ?? "" }
                preloadSplitValues()
            }
            .onChange(of: splitType) { _ in
                preloadSplitValues()
            }
        }
    }

    private func preloadSplitValues() {
        switch splitType {
        case .custom:
            for p in participants { splitValues[p.id] = splitValues[p.id] ?? "" }
        case .percent:
            let per = participants.isEmpty ? 0 : 100.0 / Double(participants.count)
            for p in participants { splitValues[p.id] = String(format: "%.2f", per) }
        case .equal:
            splitValues = [:]
        }
    }

    @MainActor
    private func saveExpense() async {
        errorMessage = nil
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Title is required."
            return
        }
        guard let amountValue = Double(amount), amountValue > 0 else {
            errorMessage = "Enter a valid amount."
            return
        }
        guard let paidBy = participants.first(where: { $0.id == paidById }) else {
            errorMessage = "Select who paid."
            return
        }

        let entries: [SplitEntry]
        switch splitType {
        case .equal:
            let each = amountValue / max(Double(participants.count), 1)
            entries = participants.map { SplitEntry(id: UUID().uuidString, participantId: $0.id, value: each) }
        case .custom:
            let values = participants.map { Double(splitValues[$0.id, default: "0"]) ?? 0 }
            let total = values.reduce(0, +)
            if abs(total - amountValue) > 0.01 {
                errorMessage = "Custom split must equal the total amount."
                return
            }
            entries = zip(participants, values).map { person, value in
                SplitEntry(id: UUID().uuidString, participantId: person.id, value: value)
            }
        case .percent:
            let values = participants.map { Double(splitValues[$0.id, default: "0"]) ?? 0 }
            let total = values.reduce(0, +)
            if abs(total - 100) > 0.1 {
                errorMessage = "Percent split must equal 100%."
                return
            }
            entries = zip(participants, values).map { person, value in
                SplitEntry(id: UUID().uuidString, participantId: person.id, value: value)
            }
        }

        let expense = Expense(
            id: UUID().uuidString,
            tripId: tripId,
            title: title,
            amount: amountValue,
            currencyCode: "",
            exchangeRateToBase: nil,
            date: date,
            category: category,
            paidBy: paidBy,
            split: Split(type: splitType, entries: entries)
        )

        do {
            try await repository.createExpense(expense)
            FirebaseService.log("expense_created")
            onSave?()
            dismiss()
        } catch {
            errorMessage = "Unable to save expense."
        }
    }
}
#Preview("AddEditExpenseView") {
    let trip = MockTripRepository.tripsStore.first
    let participants = trip?.participants ?? MockData.participants
    return AddEditExpenseView(tripId: trip?.id ?? "trip-1", participants: participants)
}

