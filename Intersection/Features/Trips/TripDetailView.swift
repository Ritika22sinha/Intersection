import SwiftUI

struct TripDetailView: View {
    let tripId: String
    @State private var viewModel = TripDetailViewModel(
        tripRepository: FirebaseTripRepository(),
        expenseRepository: FirebaseExpenseRepository()
    )
    @State private var showAddExpense = false
    @State private var showInvite = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.l) {
                if let trip = viewModel.trip {
                    TripSummaryHeader(trip: trip)
                    ParticipantsSection(trip: trip, expenses: viewModel.expenses)
                    ExpenseList(expenses: viewModel.expenses)
                } else {
                    ProgressView()
                }
            }
            .padding(DS.Spacing.l)
        }
        .background(DS.Colors.background)
        .navigationTitle(viewModel.trip?.name ?? "Trip")
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button("Invite") { showInvite = true }
                Button("Add Expense") { showAddExpense = true }
            }
        }
        .onAppear { viewModel.load(tripId: tripId) }
        .sheet(isPresented: $showAddExpense) {
            if let trip = viewModel.trip {
                AddEditExpenseView(
                    tripId: trip.id,
                    participants: trip.participants,
                    onSave: { viewModel.load(tripId: trip.id) }
                )
            }
        }
        .sheet(isPresented: $showInvite) {
            if let trip = viewModel.trip {
                TripInviteView(trip: trip)
            }
        }
    }
}

struct TripSummaryHeader: View {
    let trip: Trip

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: DS.Spacing.s) {
                Text("Total Spent")
                    .font(.dsCaption())
                    .foregroundStyle(DS.Colors.textSecondary)
                Text(trip.totalSpent.numberString())
                    .font(.dsTitle())
                    .foregroundStyle(DS.Colors.textPrimary)
                if !trip.description.isEmpty {
                    Text(trip.description)
                        .font(.dsBody())
                        .foregroundStyle(DS.Colors.textSecondary)
                }
            }
        }
    }
}

struct ParticipantsSection: View {
    let trip: Trip
    let expenses: [Expense]

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.s) {
            Text("Participants")
                .font(.dsCaption())
                .foregroundStyle(DS.Colors.textSecondary)

            NavigationLink {
                ParticipantsSummaryView(trip: trip, expenses: expenses)
            } label: {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: DS.Spacing.s) {
                        ForEach(trip.participants) { person in
                            Pill(title: person.name, isSelected: person.role == .owner)
                        }
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }
}

struct ExpenseList: View {
    let expenses: [Expense]

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.s) {
            Text("Expenses")
                .font(.dsCaption())
                .foregroundStyle(DS.Colors.textSecondary)
            if expenses.isEmpty {
                Card {
                    Text("No expenses yet.")
                        .font(.dsBody())
                        .foregroundStyle(DS.Colors.textSecondary)
                }
            } else {
                ForEach(expenses) { expense in
                    Card {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(expense.title)
                                    .font(.dsBody().weight(.semibold))
                                Text(expense.category.label)
                                    .font(.dsCaption())
                                    .foregroundStyle(DS.Colors.textSecondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text(expense.amount.numberString())
                                    .font(.dsBody().weight(.semibold))
                            }
                        }
                    }
                }
            }
        }
    }
}
