import SwiftUI

struct ExpensesRootView: View {
    @State private var viewModel = ExpensesViewModel(repository: FirebaseExpenseRepository())
    @State private var trips: [Trip] = []

    var body: some View {
        NavigationStack {
            ExpensesListView(viewModel: viewModel, trips: trips)
                .navigationTitle("Expenses")
        }
        .task {
            trips = (try? await FirebaseTripRepository().trips()) ?? []
            await viewModel.loadAll(tripIds: trips.map { $0.id })
        }
    }
}
