import SwiftUI

struct ManageParticipantsView: View {
    let participants: [Participant]

    var body: some View {
        List {
            ForEach(participants) { person in
                HStack {
                    VStack(alignment: .leading) {
                        Text(person.name)
                        Text(person.email)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if person.role == .owner {
                        Text("Owner")
                            .font(.caption)
                            .foregroundStyle(DS.Colors.primary)
                    }
                }
            }
        }
        .navigationTitle("Participants")
    }
}
