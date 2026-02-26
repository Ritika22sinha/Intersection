import SwiftUI

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon) }
                Text(title)
                    .font(.dsBody().weight(.semibold))
            }
            .foregroundStyle(.white)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [DS.Colors.primary, DS.Colors.primary.opacity(0.85)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.m))
            .shadow(color: DS.Colors.glow, radius: 12, x: 0, y: 6)
        }
    }
}

struct SecondaryButton: View {
    let title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.dsBody().weight(.semibold))
                .foregroundStyle(DS.Colors.primary)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(DS.Colors.card)
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.m)
                        .stroke(DS.Colors.primary.opacity(0.2), lineWidth: 1)
                )
        }
    }
}

struct Card<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(DS.Spacing.m)
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.m)
                    .fill(DS.Colors.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.m)
                    .stroke(DS.Colors.border, lineWidth: 1)
            )
            .cardShadow()
    }
}

struct Pill: View {
    let title: String
    var isSelected: Bool = false

    var body: some View {
        Text(title)
            .font(.dsCaption())
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? DS.Colors.primary.opacity(0.15) : DS.Colors.card)
            .foregroundStyle(isSelected ? DS.Colors.primary : DS.Colors.textSecondary)
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(DS.Colors.border, lineWidth: 1)
            )
    }
}

struct InputField: View {
    let title: String
    var placeholder: String
    @Binding var text: String
    var isSecure: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.dsCaption())
                .foregroundStyle(DS.Colors.textSecondary)
            if isSecure {
                SecureField(placeholder, text: $text)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } else {
                TextField(placeholder, text: $text)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
        }
        .padding(12)
        .background(DS.Colors.card)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.s))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.s)
                .stroke(DS.Colors.border, lineWidth: 1)
        )
    }
}

struct FloatingActionButton: View {
    let title: String
    var icon: String = "plus"
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(title)
                    .font(.dsBody().weight(.semibold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: [DS.Colors.primary, DS.Colors.primary.opacity(0.85)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(Capsule())
            .shadow(color: DS.Colors.glow, radius: 12, x: 0, y: 6)
        }
    }
}
#Preview("PrimaryButton") {
    PrimaryButton(title: "Tap Me", action: {})
        .padding()
        .background(DS.Colors.background)
}

#Preview("SecondaryButton") {
    SecondaryButton(title: "Tap Me", action: {})
        .padding()
        .background(DS.Colors.background)
}

#Preview("Card") {
    Card { Text("Card Content") }
        .padding()
        .background(DS.Colors.background)
}

#Preview("Pill") {
    VStack(spacing: 12) {
        Pill(title: "Option", isSelected: false)
        Pill(title: "Selected", isSelected: true)
    }
    .padding()
    .background(DS.Colors.background)
}

#Preview("InputField") {
    @Previewable @State var text: String = ""
    VStack(spacing: 16) {
        InputField(title: "Email", placeholder: "you@example.com", text: $text)
        InputField(title: "Password", placeholder: "••••••••", text: $text, isSecure: true)
    }
    .padding()
    .background(DS.Colors.background)
}

#Preview("FloatingActionButton") {
    FloatingActionButton(title: "Add", action: {})
        .padding()
        .background(DS.Colors.background)
}

