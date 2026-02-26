import SwiftUI
import Observation

struct TripsListView: View {
    @Bindable var viewModel: TripsViewModel
    let onCreate: () -> Void
    let onJoin: () -> Void

    var activeTrips: [Trip] {
        viewModel.trips.filter { $0.endDate >= Date() }
    }

    var pastTrips: [Trip] {
        viewModel.trips.filter { $0.endDate < Date() }
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.l) {
                    if viewModel.trips.isEmpty {
                        EmptyStateView(
                            title: "No trips yet",
                            message: "Create your first trip or join a friend’s trip.",
                            actionTitle: "New Trip",
                            action: onCreate
                        )
                        SecondaryButton(title: "Join Trip", action: onJoin)
                    } else {
                        if !activeTrips.isEmpty {
                            SectionHeader(title: "Active")
                            ForEach(activeTrips) { trip in
                                NavigationLink(value: trip.id) {
                                    TripCard(trip: trip)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        Task { await viewModel.deleteTrip(id: trip.id) }
                                    } label: {
                                        Label("Delete Trip", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        if !pastTrips.isEmpty {
                            SectionHeader(title: "Past")
                            ForEach(pastTrips) { trip in
                                NavigationLink(value: trip.id) {
                                    TripCard(trip: trip)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        Task { await viewModel.deleteTrip(id: trip.id) }
                                    } label: {
                                        Label("Delete Trip", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(DS.Spacing.l)
            }
            .background(DS.Colors.background)
            .navigationDestination(for: String.self) { tripId in
                TripDetailView(tripId: tripId)
            }

            FloatingActionButton(title: "New Trip", action: onCreate)
                .padding(DS.Spacing.l)
        }
    }
}

struct TripCard: View {
    let trip: Trip

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: DS.Spacing.s) {
                Text(trip.name)
                    .font(.dsHeadline())
                    .foregroundStyle(DS.Colors.textPrimary)
                Text("\(Formatters.shortDate.string(from: trip.startDate)) – \(Formatters.shortDate.string(from: trip.endDate))")
                    .font(.dsCaption())
                    .foregroundStyle(DS.Colors.textSecondary)
                HStack {
                    Text(trip.totalSpent.numberString())
                        .font(.dsBody().weight(.semibold))
                        .foregroundStyle(DS.Colors.primary)
                    Spacer()
                    Text("\(trip.participants.count) people")
                        .font(.dsCaption())
                        .foregroundStyle(DS.Colors.textSecondary)
                }
            }
        }
    }
}

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.dsCaption().weight(.semibold))
            .foregroundStyle(DS.Colors.textSecondary)
            .padding(.bottom, 4)
    }
}

struct EmptyStateView: View {
    let title: String
    let message: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: DS.Spacing.m) {
            Text(title)
                .font(.dsHeadline())
            Text(message)
                .font(.dsBody())
                .foregroundStyle(DS.Colors.textSecondary)
            PrimaryButton(title: actionTitle, action: action)
        }
        .padding(DS.Spacing.l)
        .background(DS.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.m))
    }
}
