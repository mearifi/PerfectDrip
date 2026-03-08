import SwiftUI

/// A rounded card showing a label and a value
struct InfoCard: View {
    let label: String
    let value: String
    var subValue: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.brewCaption)
                .foregroundColor(.brewSecondary)
                .textCase(.uppercase)
                .tracking(0.8)

            Text(value)
                .font(.brewTitle)
                .foregroundColor(.brewText)

            if let sub = subValue {
                Text(sub)
                    .font(.brewCaption)
                    .foregroundColor(.brewSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.7))
                .shadow(color: .brewBrown.opacity(0.08), radius: 4, x: 0, y: 2)
        )
    }
}

/// A full-width row card
struct RowCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.7))
                    .shadow(color: .brewBrown.opacity(0.08), radius: 4, x: 0, y: 2)
            )
    }
}

#Preview {
    VStack(spacing: 12) {
        InfoCard(label: "Coffee", value: "31.3g")
        InfoCard(label: "Water", value: "500g", subValue: "at 93°C")
    }
    .padding()
    .background(Color.brewBackground)
}
