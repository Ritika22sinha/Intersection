import SwiftUI
import Observation

struct CreateTripView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: TripsViewModel
    let owner: User?

    @State private var name = ""
    @State private var description = ""
    @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(86400 * 3)
    @State private var errorMessage: String? = nil

    @State private var participants: [Participant] = []
    @State private var newParticipantName = ""
    @State private var newParticipantEmail = ""

    private let defaultCurrency = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.l) {
                    Text("Trip details")
                        .font(.dsHeadline())

                    InputField(title: "Trip name", placeholder: "Weekend getaway", text: $name)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Description")
                            .font(.dsCaption())
                            .foregroundStyle(DS.Colors.textSecondary)
                        TextEditor(text: $description)
                            .frame(minHeight: 100)
                            .padding(8)
                            .background(DS.Colors.card)
                            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.s))
                            .overlay(
                                RoundedRectangle(cornerRadius: DS.Radius.s)
                                    .stroke(DS.Colors.border, lineWidth: 1)
                            )
                    }

                    VStack(alignment: .leading, spacing: DS.Spacing.s) {
                        DatePicker("Start", selection: $startDate, displayedComponents: .date)
                        DatePicker("End", selection: $endDate, displayedComponents: .date)
                    }
                    .font(.dsBody())

                    VStack(alignment: .leading, spacing: DS.Spacing.s) {
                        Text("Participants")
                            .font(.dsCaption())
                            .foregroundStyle(DS.Colors.textSecondary)

                        VStack(spacing: DS.Spacing.s) {
                            InputField(title: "Name", placeholder: "Alex", text: $newParticipantName)
                            InputField(title: "Email", placeholder: "alex@mail.com", text: $newParticipantEmail)
                            SecondaryButton(title: "Add Participant") {
                                let trimmedEmail = newParticipantEmail.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard !trimmedEmail.isEmpty else { return }
                                let name = newParticipantName.trimmingCharacters(in: .whitespacesAndNewlines)
                                let displayName = name.isEmpty ? trimmedEmail.split(separator: "@").first.map(String.init) ?? "Guest" : name
                                let participant = Participant(id: UUID().uuidString, name: displayName, email: trimmedEmail, role: .member)
                                participants.append(participant)
                                newParticipantName = ""
                                newParticipantEmail = ""
                            }
                        }

                        if participants.isEmpty {
                            Text("Add people by email to split expenses later.")
                                .font(.dsCaption())
                                .foregroundStyle(DS.Colors.textSecondary)
                        } else {
                            ForEach(participants) { person in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(person.name)
                                        Text(person.email)
                                            .font(.dsCaption())
                                            .foregroundStyle(DS.Colors.textSecondary)
                                    }
                                    Spacer()
                                    Button(role: .destructive) {
                                        participants.removeAll { $0.id == person.id }
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                }
                                .padding(8)
                                .background(DS.Colors.card)
                                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.s))
                            }
                        }
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.dsCaption())
                            .foregroundStyle(.red)
                    }

                    PrimaryButton(title: "Save Trip") {
                        Task { await saveTrip() }
                    }
                }
                .padding(DS.Spacing.l)
            }
            .background(DS.Colors.background)
            .navigationTitle("New Trip")
            .toolbar {
                Button("Close") { dismiss() }
            }
        }
    }

    @MainActor
    private func saveTrip() async {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Trip name is required."
            return
        }
        guard endDate >= startDate else {
            errorMessage = "End date must be after start date."
            return
        }

        var finalParticipants = participants
        if let owner {
            let ownerParticipant = Participant(id: owner.id, name: owner.name, email: owner.email, role: .owner)
            finalParticipants.insert(ownerParticipant, at: 0)
        }

        await viewModel.createTrip(
            name: name,
            description: description,
            startDate: startDate,
            endDate: endDate,
            baseCurrency: defaultCurrency,
            participants: finalParticipants
        )
        FirebaseService.log("trip_created")
        dismiss()
    }
}
