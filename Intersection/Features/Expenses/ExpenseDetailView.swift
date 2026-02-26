import SwiftUI

struct ExpenseDetailView: View {
    let expenseId: String
    let participants: [Participant]

    private var expense: Expense? {
        ExpenseCache.shared.get(expenseId)
    }

    var body: some View {
        ScrollView {
            if let expense {
                VStack(alignment: .leading, spacing: DS.Spacing.l) {
                    Card {
                        VStack(alignment: .leading, spacing: DS.Spacing.s) {
                            Text(expense.title)
                                .font(.dsHeadline())
                            Text(expense.amount.numberString())
                                .font(.dsTitle())
                                .foregroundStyle(DS.Colors.primary)
                            Text("\(expense.category.label) • \(Formatters.shortDate.string(from: expense.date))")
                                .font(.dsCaption())
                                .foregroundStyle(DS.Colors.textSecondary)
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: DS.Spacing.s) {
                            Text("Paid by")
                                .font(.dsCaption())
                                .foregroundStyle(DS.Colors.textSecondary)
                            Text(expense.paidBy.name)
                                .font(.dsBody().weight(.semibold))
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: DS.Spacing.s) {
                            Text("Split")
                                .font(.dsCaption())
                                .foregroundStyle(DS.Colors.textSecondary)
                            ForEach(expense.split.entries) { entry in
                                HStack {
                                    Text(participantName(for: entry.participantId))
                                    Spacer()
                                    switch expense.split.type {
                                    case .percent:
                                        Text("\(entry.value.numberString())%")
                                            .font(.dsBody().weight(.semibold))
                                    default:
                                        Text(entry.value.numberString())
                                            .font(.dsBody().weight(.semibold))
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(DS.Spacing.l)
            } else {
                ProgressView()
                    .padding(DS.Spacing.l)
            }
        }
        .background(DS.Colors.background)
        .navigationTitle("Expense")
    }

    private func participantName(for id: String) -> String {
        participants.first { $0.id == id }?.name ?? "Member"
    }
}
