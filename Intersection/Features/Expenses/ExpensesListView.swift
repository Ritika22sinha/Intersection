import SwiftUI
import Observation

struct ExpensesListView: View {
    @Bindable var viewModel: ExpensesViewModel
    let trips: [Trip]
    @State private var showAdd = false

    @State private var selectedTripId: String? = nil
    @State private var selectedCategory: ExpenseCategory? = nil

    private var filteredExpenses: [Expense] {
        viewModel.expenses.filter { expense in
            let tripMatch = selectedTripId == nil || expense.tripId == selectedTripId
            let categoryMatch = selectedCategory == nil || expense.category == selectedCategory
            return tripMatch && categoryMatch
        }
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.m) {
                    if viewModel.expenses.isEmpty {
                        EmptyStateView(
                            title: "No expenses yet",
                            message: trips.isEmpty ? "Create a trip first to add expenses." : "Add your first expense to see it here.",
                            actionTitle: "Add Expense",
                            action: {
                                if !trips.isEmpty { showAdd = true }
                            }
                        )
                    } else {
                        FilterSection(
                            trips: trips,
                            selectedTripId: $selectedTripId,
                            selectedCategory: $selectedCategory
                        )

                        if filteredExpenses.isEmpty {
                            Card {
                                Text("No expenses match these filters.")
                                    .font(.dsBody())
                                    .foregroundStyle(DS.Colors.textSecondary)
                            }
                        } else {
                            ForEach(filteredExpenses) { expense in
                                NavigationLink(value: expense) {
                                    ExpenseRow(expense: expense, tripName: tripName(for: expense.tripId))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(DS.Spacing.l)
            }
            .background(DS.Colors.background)
            .navigationDestination(for: Expense.self) { expense in
                ExpenseDetailView(expenseId: expense.id, participants: tripParticipants(for: expense.tripId))
            }

            if !trips.isEmpty {
                FloatingActionButton(title: "Add", action: { showAdd = true })
                    .padding(DS.Spacing.l)
            }
        }
        .sheet(isPresented: $showAdd) {
            AddEditExpenseView(
                tripId: selectedTripId ?? trips.first?.id ?? "",
                participants: (trips.first { $0.id == (selectedTripId ?? trips.first?.id) }?.participants) ?? MockData.participants,
                onSave: {
                    Task { await viewModel.loadAll(tripIds: trips.map { $0.id }) }
                }
            )
        }
    }

    private func tripName(for id: String) -> String {
        trips.first { $0.id == id }?.name ?? "Trip"
    }

    private func tripParticipants(for id: String) -> [Participant] {
        trips.first { $0.id == id }?.participants ?? []
    }
}

struct FilterSection: View {
    let trips: [Trip]
    @Binding var selectedTripId: String?
    @Binding var selectedCategory: ExpenseCategory?

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.s) {
            Text("Trip")
                .font(.dsCaption())
                .foregroundStyle(DS.Colors.textSecondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DS.Spacing.s) {
                    FilterChip(title: "All", isSelected: selectedTripId == nil) {
                        selectedTripId = nil
                    }
                    ForEach(trips) { trip in
                        FilterChip(title: trip.name, isSelected: selectedTripId == trip.id) {
                            selectedTripId = trip.id
                        }
                    }
                }
            }

            Text("Category")
                .font(.dsCaption())
                .foregroundStyle(DS.Colors.textSecondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DS.Spacing.s) {
                    FilterChip(title: "All", isSelected: selectedCategory == nil) {
                        selectedCategory = nil
                    }
                    ForEach(ExpenseCategory.allCases) { category in
                        FilterChip(title: category.label, isSelected: selectedCategory == category) {
                            selectedCategory = category
                        }
                    }
                }
            }
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.dsCaption())
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? DS.Colors.primary.opacity(0.15) : DS.Colors.card)
                .foregroundStyle(isSelected ? DS.Colors.primary : DS.Colors.textSecondary)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(DS.Colors.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct ExpenseRow: View {
    let expense: Expense
    let tripName: String

    var body: some View {
        Card {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(expense.title)
                        .font(.dsBody().weight(.semibold))
                    Text("\(tripName) • \(expense.category.label)")
                        .font(.dsCaption())
                        .foregroundStyle(DS.Colors.textSecondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(expense.amount.numberString())
                        .font(.dsBody().weight(.semibold))
                    Text(Formatters.shortDate.string(from: expense.date))
                        .font(.dsCaption())
                        .foregroundStyle(DS.Colors.textSecondary)
                }
            }
        }
    }
}
#Preview {
    let vm = ExpensesViewModel(repository: MockExpenseRepository())
    NavigationStack {
        ExpensesListView(viewModel: vm, trips: MockTripRepository.tripsStore)
    }
}
