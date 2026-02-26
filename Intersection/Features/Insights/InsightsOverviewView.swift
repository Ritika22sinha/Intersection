import SwiftUI

struct InsightsOverviewView: View {
    @State private var expenses: [Expense] = []
    @State private var participants: [Participant] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.l) {
                HeroCard(total: totalSpend())

                SectionHeaderView(title: "Quick stats")
                StatsGrid(
                    total: totalSpend(),
                    expenseCount: expenses.count,
                    participantCount: participants.count,
                    mostPaid: topPayer()?.1 ?? 0
                )

                SectionHeaderView(title: "By category")
                CategoryCard(items: categoryBreakdown(), total: totalSpend())

                SectionHeaderView(title: "Most / least paid")
                MostLeastCard(most: topPayer(), least: leastPayer())

                SectionHeaderView(title: "Participant balances")
                BalancesCard(participants: participants, expenses: expenses)

                SectionHeaderView(title: "Paid by participant")
                PaidByParticipantCard(participants: participants, expenses: expenses)
            }
            .padding(DS.Spacing.l)
        }
        .background(DS.Colors.background)
        .task {
            await load()
        }
    }

    private func load() async {
        let trips = (try? await FirebaseTripRepository().trips()) ?? []
        participants = uniqueParticipants(from: trips)
        var allExpenses: [Expense] = []
        for trip in trips {
            if let items = try? await FirebaseExpenseRepository().expenses(tripId: trip.id) {
                allExpenses.append(contentsOf: items)
            }
        }
        expenses = allExpenses
    }

    private func uniqueParticipants(from trips: [Trip]) -> [Participant] {
        var seen: Set<String> = []
        return trips.flatMap { $0.participants }.filter { seen.insert($0.id).inserted }
    }

    private func totalSpend() -> Double {
        expenses.map { $0.amount }.reduce(0, +)
    }

    private func categoryBreakdown() -> [(String, Double)] {
        let grouped = Dictionary(grouping: expenses, by: { $0.category.label })
        return grouped.map { ($0.key, $0.value.map { $0.amount }.reduce(0, +)) }
            .sorted { $0.1 > $1.1 }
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
                let count = max(Double(participants.count), 1)
                return partial + (expense.amount / count)
            case .custom:
                return partial + (entry?.value ?? 0)
            case .percent:
                let pct = entry?.value ?? 0
                return partial + (expense.amount * pct / 100)
            }
        }
    }

    private func topPayer() -> (String, Double)? {
        let values = participants.map { ($0.name, totalPaid(by: $0)) }
        return values.max { $0.1 < $1.1 }
    }

    private func leastPayer() -> (String, Double)? {
        let values = participants.map { ($0.name, totalPaid(by: $0)) }
        return values.min { $0.1 < $1.1 }
    }

    private func maxPaid() -> Double {
        participants.map { totalPaid(by: $0) }.max() ?? 0
    }
}

struct SectionHeaderView: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.dsCaption().weight(.semibold))
            .foregroundStyle(DS.Colors.textSecondary)
            .textCase(.uppercase)
    }
}

struct HeroCard: View {
    let total: Double

    var body: some View {
        Card {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Total spend")
                        .font(.dsCaption())
                        .foregroundStyle(DS.Colors.textSecondary)
                    Text(total.numberString())
                        .font(.dsTitle())
                        .foregroundStyle(DS.Colors.textPrimary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .fill(DS.Colors.primary.opacity(0.15))
                        .frame(width: 56, height: 56)
                    Image(systemName: "chart.bar.xaxis")
                        .foregroundStyle(DS.Colors.primary)
                }
            }
        }
    }
}

struct StatsGrid: View {
    let total: Double
    let expenseCount: Int
    let participantCount: Int
    let mostPaid: Double

    private let columns = [
        GridItem(.flexible(), spacing: DS.Spacing.m),
        GridItem(.flexible(), spacing: DS.Spacing.m)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: DS.Spacing.m) {
            StatTile(title: "Expenses", value: "\(expenseCount)", icon: "list.bullet")
            StatTile(title: "Participants", value: "\(participantCount)", icon: "person.2")
            StatTile(title: "Most paid", value: mostPaid.numberString(), icon: "arrow.up")
            StatTile(title: "Average", value: average().numberString(), icon: "chart.line.uptrend.xyaxis")
        }
    }

    private func average() -> Double {
        expenseCount == 0 ? 0 : total / Double(expenseCount)
    }
}

struct StatTile: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        Card {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.dsCaption())
                        .foregroundStyle(DS.Colors.textSecondary)
                    Text(value)
                        .font(.dsHeadline())
                        .foregroundStyle(DS.Colors.textPrimary)
                }
                Spacer()
                Image(systemName: icon)
                    .foregroundStyle(DS.Colors.primary)
            }
        }
    }
}

struct CategoryCard: View {
    let items: [(String, Double)]
    let total: Double

    var body: some View {
        Card {
            if items.isEmpty {
                EmptyMiniState(text: "No category data yet")
            } else {
                VStack(alignment: .leading, spacing: DS.Spacing.s) {
                    ForEach(items, id: \.0) { item in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(item.0)
                                    .font(.dsBody().weight(.semibold))
                                Spacer()
                                Text(item.1.numberString())
                                    .font(.dsCaption())
                                    .foregroundStyle(DS.Colors.textSecondary)
                            }
                            ProgressBar(value: item.1 / max(total, 1))
                        }
                    }
                }
            }
        }
    }
}

struct MostLeastCard: View {
    let most: (String, Double)?
    let least: (String, Double)?

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: DS.Spacing.s) {
                if let most {
                    InsightRow(label: "Most", name: most.0, value: most.1)
                } else {
                    EmptyMiniState(text: "No spend data yet")
                }
                if let least {
                    InsightRow(label: "Least", name: least.0, value: least.1)
                }
            }
        }
    }
}

struct BalancesCard: View {
    let participants: [Participant]
    let expenses: [Expense]

    var body: some View {
        Card {
            if participants.isEmpty {
                EmptyMiniState(text: "No participants yet")
            } else {
                VStack(alignment: .leading, spacing: DS.Spacing.s) {
                    ForEach(participants) { person in
                        let paid = totalPaid(by: person)
                        let owed = totalOwed(for: person)
                        let balance = paid - owed
                        HStack {
                            Text(person.name)
                                .frame(width: 90, alignment: .leading)
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("Paid: \(paid.numberString())")
                                    .font(.dsCaption())
                                    .foregroundStyle(DS.Colors.textSecondary)
                                Text("Owes: \(owed.numberString())")
                                    .font(.dsCaption())
                                    .foregroundStyle(DS.Colors.textSecondary)
                            }
                            Text(balance.numberString())
                                .font(.dsBody().weight(.semibold))
                                .foregroundStyle(balance >= 0 ? DS.Colors.primary : DS.Colors.accent)
                        }
                        Divider().opacity(0.2)
                    }
                }
            }
        }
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
                let count = max(Double(participants.count), 1)
                return partial + (expense.amount / count)
            case .custom:
                return partial + (entry?.value ?? 0)
            case .percent:
                let pct = entry?.value ?? 0
                return partial + (expense.amount * pct / 100)
            }
        }
    }
}

struct PaidByParticipantCard: View {
    let participants: [Participant]
    let expenses: [Expense]

    var body: some View {
        Card {
            if participants.isEmpty {
                EmptyMiniState(text: "No participants yet")
            } else {
                VStack(alignment: .leading, spacing: DS.Spacing.s) {
                    ForEach(participants) { person in
                        let paid = totalPaid(by: person)
                        HStack {
                            Text(person.name)
                                .frame(width: 90, alignment: .leading)
                            ProgressBar(value: paid / max(maxPaid(), 1))
                            Text(paid.numberString())
                                .font(.dsCaption())
                                .foregroundStyle(DS.Colors.textSecondary)
                        }
                    }
                }
            }
        }
    }

    private func totalPaid(by person: Participant) -> Double {
        expenses.filter { $0.paidBy.id == person.id }.map { $0.amount }.reduce(0, +)
    }

    private func maxPaid() -> Double {
        participants.map { totalPaid(by: $0) }.max() ?? 0
    }
}

struct ProgressBar: View {
    let value: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(DS.Colors.border)
                Capsule().fill(DS.Colors.primary)
                    .frame(width: geo.size.width * value)
            }
        }
        .frame(height: 10)
    }
}

struct EmptyMiniState: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.dsBody())
            .foregroundStyle(DS.Colors.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct InsightRow: View {
    let label: String
    let name: String
    let value: Double

    var body: some View {
        HStack {
            Text(label)
                .font(.dsCaption())
                .foregroundStyle(DS.Colors.textSecondary)
            Spacer()
            Text(name)
                .font(.dsBody().weight(.semibold))
            Text(value.numberString())
                .font(.dsBody().weight(.semibold))
                .foregroundStyle(DS.Colors.primary)
        }
    }
}
