import SwiftUI

struct ParticipantsSummaryView: View {
    let trip: Trip
    let expenses: [Expense]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.l) {
                ForEach(trip.participants) { person in
                    let paid = totalPaid(by: person)
                    let owed = totalOwed(for: person)
                    let balance = paid - owed

                    Card {
                        VStack(alignment: .leading, spacing: DS.Spacing.s) {
                            HStack {
                                Text(person.name)
                                    .font(.dsHeadline())
                                Spacer()
                                ShareLink(item: shareText(for: person, owed: owed)) {
                                    Image(systemName: "square.and.arrow.up")
                                        .foregroundStyle(DS.Colors.primary)
                                }
                            }
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Paid")
                                        .font(.dsCaption())
                                        .foregroundStyle(DS.Colors.textSecondary)
                                    Text(paid.numberString())
                                        .font(.dsBody().weight(.semibold))
                                }
                                Spacer()
                                VStack(alignment: .leading) {
                                    Text("Owes")
                                        .font(.dsCaption())
                                        .foregroundStyle(DS.Colors.textSecondary)
                                    Text(owed.numberString())
                                        .font(.dsBody().weight(.semibold))
                                }
                                Spacer()
                                VStack(alignment: .leading) {
                                    Text("Balance")
                                        .font(.dsCaption())
                                        .foregroundStyle(DS.Colors.textSecondary)
                                    Text(balance.numberString())
                                        .font(.dsBody().weight(.semibold))
                                        .foregroundStyle(balance >= 0 ? DS.Colors.primary : DS.Colors.accent)
                                }
                            }
                        }
                    }
                }
            }
            .padding(DS.Spacing.l)
        }
        .background(DS.Colors.background)
        .navigationTitle("Participants")
    }

    private func totalPaid(by person: Participant) -> Double {
        expenses.filter { $0.paidBy.id == person.id }.map { $0.amount }.reduce(0, +)
    }

    private func totalOwed(for person: Participant) -> Double {
        expenses.reduce(0) { partial, expense in
            let entry = expense.split.entries.first { $0.participantId == person.id }
            switch expense.split.type {
            case .equal:
                if let entry { return partial + entry.value }
                let count = max(Double(trip.participants.count), 1)
                return partial + (expense.amount / count)
            case .custom:
                return partial + (entry?.value ?? 0)
            case .percent:
                let pct = entry?.value ?? 0
                return partial + (expense.amount * pct / 100)
            }
        }
    }

    private func shareText(for person: Participant, owed: Double) -> String {
        let link = InviteLinkService.billURL(tripId: trip.id, participantId: person.id).absoluteString
        return "Bill for \(trip.name) — \(person.name) owes \(owed.numberString()). Pay here: \(link)"
    }
}
