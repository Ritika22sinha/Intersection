import SwiftUI

struct TripsRootView: View {
    let appState: AppState
    @State private var viewModel = TripsViewModel(repository: FirebaseTripRepository())
    @State private var showCreate = false
    @State private var showJoin = false

    var body: some View {
        NavigationStack {
            TripsListView(viewModel: viewModel, onCreate: { showCreate = true }, onJoin: { showJoin = true })
                .navigationTitle("Trips")
                .toolbar {
                    Button("Join") { showJoin = true }
                }
                .sheet(isPresented: $showCreate) {
                    CreateTripView(viewModel: viewModel, owner: appState.currentUser)
                }
                .sheet(isPresented: $showJoin) {
                    JoinTripView(appState: appState, onJoined: {
                        Task { await viewModel.load() }
                    })
                }
        }
        .onAppear {
            Task { await viewModel.load() }
        }
    }
}
