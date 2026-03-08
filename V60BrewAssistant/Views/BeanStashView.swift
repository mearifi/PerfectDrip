import SwiftUI

struct BeanStashView: View {
    @EnvironmentObject var beanStore: BeanStore
    @EnvironmentObject var settings:  SettingsStore
    @Environment(\.dismiss) private var dismiss

    @State private var showAddBean = false
    @State private var editingBean: CoffeeBean? = nil

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.brewBackground.ignoresSafeArea()

                if beanStore.beans.isEmpty {
                    emptyState
                } else {
                    beanGrid
                }
            }
            .navigationTitle(settings.t("bean.stash"))
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(settings.t("history.close")) { dismiss() }
                        .foregroundColor(.brewBrown)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddBean = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.brewBrown)
                    }
                    .accessibilityLabel(settings.t("bean.addBean"))
                }
            }
            .sheet(isPresented: $showAddBean) { BeanEditorView() }
            .sheet(item: $editingBean)        { bean in BeanEditorView(existing: bean) }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bag.fill")
                .font(.system(size: 52))
                .foregroundColor(.brewTan)
            Text(settings.t("bean.empty"))
                .font(.brewTitle)
                .foregroundColor(.brewText)
            Text(settings.t("bean.emptySub"))
                .font(.brewBody)
                .foregroundColor(.brewSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button {
                showAddBean = true
            } label: {
                Label(settings.t("bean.addBean"), systemImage: "camera.viewfinder")
            }
            .buttonStyle(BrewPrimaryButtonStyle())
            .padding(.horizontal, 40)
            .padding(.top, 8)
        }
    }

    // MARK: - Bean Grid

    private var beanGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(beanStore.beans) { bean in
                    beanCard(bean)
                        .contextMenu {
                            Button {
                                editingBean = bean
                            } label: {
                                Label(settings.t("bean.editBean"), systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                beanStore.delete(bean)
                            } label: {
                                Label(settings.t("bean.delete"), systemImage: "trash")
                            }
                        }
                        .onTapGesture { editingBean = bean }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }

    // MARK: - Bean Card

    private func beanCard(_ bean: CoffeeBean) -> some View {
        VStack(alignment: .leading, spacing: 0) {

            // Photo / Placeholder
            Group {
                if let data = bean.photoData, let img = UIImage(data: data) {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 110)
                        .clipped()
                } else {
                    ZStack {
                        LinearGradient(
                            colors: [Color.brewBrown.opacity(0.15), Color.brewTan.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        Image(systemName: "bag.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.brewBrown.opacity(0.5))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 110)
                }
            }
            .clipped()

            // Info
            VStack(alignment: .leading, spacing: 4) {
                if !bean.roaster.isEmpty {
                    Text(bean.roaster)
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundColor(.brewBrown)
                        .textCase(.uppercase)
                        .tracking(0.4)
                        .lineLimit(1)
                }

                Text(bean.name.isEmpty ? settings.t("bean.name") : bean.name)
                    .font(.brewHeadline)
                    .foregroundColor(bean.name.isEmpty ? .brewSecondary : .brewText)
                    .lineLimit(2)

                HStack(spacing: 4) {
                    if !bean.origin.isEmpty {
                        Text(bean.origin)
                            .font(.system(size: 11, design: .rounded))
                            .foregroundColor(.brewSecondary)
                            .lineLimit(1)
                        Text("·")
                            .font(.system(size: 11))
                            .foregroundColor(.brewSecondary)
                    }
                    Text(bean.roastLevel.rawValue)
                        .font(.system(size: 11, design: .rounded))
                        .foregroundColor(.brewSecondary)
                }

                if !bean.flavorLabel.isEmpty {
                    Text(bean.flavorLabel)
                        .font(.system(size: 10, design: .rounded))
                        .foregroundColor(.brewSecondary.opacity(0.8))
                        .lineLimit(1)
                        .padding(.top, 2)
                }
            }
            .padding(10)
        }
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.brewCard)
                .shadow(color: .brewBrown.opacity(0.1), radius: 5, y: 2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

#Preview {
    BeanStashView()
        .environmentObject(BeanStore())
        .environmentObject(SettingsStore())
}
