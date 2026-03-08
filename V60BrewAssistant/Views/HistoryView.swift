import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var history:   HistoryStore
    @EnvironmentObject var beanStore: BeanStore
    @EnvironmentObject var settings:  SettingsStore
    @Environment(\.dismiss) private var dismiss

    @State private var showClearAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.brewBackground.ignoresSafeArea()

                if history.sessions.isEmpty {
                    emptyState
                } else {
                    sessionList
                }
            }
            .navigationTitle(settings.t("history.title"))
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(settings.t("history.close")) { dismiss() }
                        .foregroundColor(.brewBrown)
                }

                if !history.sessions.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(settings.t("history.clearAll")) { showClearAlert = true }
                            .foregroundColor(.red)
                    }
                }
            }
            .alert(settings.t("history.clearAlert"), isPresented: $showClearAlert) {
                Button(settings.t("history.clearAll"), role: .destructive) { history.deleteAll() }
                Button(settings.t("profile.cancel"), role: .cancel) {}
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 52))
                .foregroundColor(.brewTan)
            Text(settings.t("history.empty"))
                .font(.brewTitle)
                .foregroundColor(.brewText)
            Text(settings.t("history.emptySub"))
                .font(.brewBody)
                .foregroundColor(.brewSecondary)
        }
    }

    // MARK: - Session List

    private var sessionList: some View {
        List {
            ForEach(history.sessions) { session in
                sessionRow(session)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowSeparator(.hidden)
            }
            .onDelete { offsets in
                history.delete(at: offsets)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func sessionRow(_ session: BrewSession) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(session.formattedDate)
                    .font(.brewCaption)
                    .foregroundColor(.brewSecondary)
                Spacer()
                Text(session.ratioLabel)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.brewBrown))
            }

            HStack(spacing: 20) {
                metricPill(label: settings.t("history.water"), value: session.formattedWater)
                metricPill(label: settings.t("history.coffee"), value: session.formattedCoffee)
                Spacer()

                if let rating = session.rating, rating > 0 {
                    StarRatingReadOnly(rating: rating)
                }
            }

            // Linked bean
            if let beanId = session.beanId, let bean = beanStore.bean(with: beanId) {
                HStack(spacing: 5) {
                    Image(systemName: "bag.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.brewBrown)
                    Text(bean.roaster.isEmpty
                         ? bean.displayName
                         : "\(bean.roaster) · \(bean.displayName)")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(.brewBrown)
                        .lineLimit(1)
                }
                .padding(.top, 2)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.brewCard)
                .shadow(color: .brewBrown.opacity(0.08), radius: 4, y: 2)
        )
    }

    private func metricPill(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.system(size: 10, design: .rounded))
                .foregroundColor(.brewSecondary)
                .textCase(.uppercase)
                .tracking(0.5)
            Text(value)
                .font(.brewHeadline)
                .foregroundColor(.brewText)
        }
    }
}

#Preview {
    HistoryView()
        .environmentObject(HistoryStore())
        .environmentObject(BeanStore())
        .environmentObject(SettingsStore())
}
