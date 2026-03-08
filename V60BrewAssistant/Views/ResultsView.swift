import SwiftUI

struct ResultsView: View {
    @EnvironmentObject var vm:       BrewViewModel
    @EnvironmentObject var settings: SettingsStore
    @State private var navigateToGuide = false

    var body: some View {
        ZStack {
            Color.brewBackground.ignoresSafeArea()

            if let recipe = vm.recipe {
                ScrollView {
                    VStack(spacing: 20) {
                        primaryMetrics(recipe: recipe)
                        stagesCard(recipe: recipe)
                        equipmentInfo(recipe: recipe)

                        Button {
                            navigateToGuide = true
                        } label: {
                            Label(settings.t("results.startBrewing"), systemImage: "play.fill")
                        }
                        .buttonStyle(BrewPrimaryButtonStyle())
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                    .padding(.top, 8)
                }
            } else {
                Text(settings.t("results.noRecipe")).foregroundColor(.brewSecondary)
            }
        }
        .navigationTitle(settings.t("results.title"))
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(isPresented: $navigateToGuide) { BrewGuideView() }
    }

    // MARK: - Primary metrics

    @ViewBuilder
    private func primaryMetrics(recipe: BrewRecipe) -> some View {
        if recipe.isIced {
            HStack(spacing: 14) {
                InfoCard(label: settings.t("results.coffee"), value: recipe.formattedCoffee)
                InfoCard(label: settings.t("results.ratio"),  value: recipe.ratioLabel)
            }
            HStack(spacing: 14) {
                InfoCard(label: settings.t("results.hotWater"),
                         value: recipe.formattedBrewingWater,
                         subValue: "at \(recipe.formattedTemp)")
                InfoCard(label: settings.t("results.ice"),
                         value: recipe.formattedIce ?? "—",
                         subValue: settings.t("results.servingVessel"))
            }
            RowCard {
                HStack(spacing: 12) {
                    Image(systemName: "snowflake")
                        .font(.system(size: 18))
                        .foregroundColor(Color(red: 0.2, green: 0.5, blue: 0.75))
                    Text(String(format: settings.t("results.icedNote"),
                                recipe.formattedIce ?? "",
                                recipe.formattedBrewingWater))
                        .font(.brewCaption)
                        .foregroundColor(.brewSecondary)
                }
            }
        } else {
            HStack(spacing: 14) {
                InfoCard(label: settings.t("results.coffee"), value: recipe.formattedCoffee)
                InfoCard(label: settings.t("results.water"),  value: recipe.formattedWater,
                         subValue: "at \(recipe.formattedTemp)")
            }
            HStack(spacing: 14) {
                InfoCard(label: settings.t("results.ratio"),     value: recipe.ratioLabel)
                InfoCard(label: settings.t("results.brewTime"),  value: "2:30–3:00")
            }
        }
    }

    // MARK: - Pour stages

    @ViewBuilder
    private func stagesCard(recipe: BrewRecipe) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(settings.t("results.pourStages"))
                .font(.brewCaption).foregroundColor(.brewSecondary)
                .textCase(.uppercase).tracking(0.8)
                .padding(.bottom, 12)

            ForEach(Array(recipe.stages.enumerated()), id: \.element.id) { idx, stage in
                HStack(alignment: .top, spacing: 14) {
                    ZStack {
                        Circle().fill(Color.brewBrown.opacity(0.15)).frame(width: 30, height: 30)
                        Text("\(idx + 1)")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(.brewBrown)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(settings.localizedStageName(stage.name))
                                .font(.brewHeadline).foregroundColor(.brewText)
                            Spacer()
                            Text(stage.formattedTriggerTime)
                                .font(.brewCaption).foregroundColor(.brewSecondary)
                        }
                        Text("\(settings.t("results.pourTo")) \(stage.formattedTarget)")
                            .font(.brewBody).foregroundColor(.brewBrown)
                    }
                }
                .padding(.vertical, 10)

                if idx < recipe.stages.count - 1 {
                    HStack {
                        Spacer().frame(width: 44)
                        Divider().background(Color.brewSeparator)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.brewCard)
                .shadow(color: .brewBrown.opacity(0.08), radius: 5, y: 2)
        )
    }

    // MARK: - Equipment

    @ViewBuilder
    private func equipmentInfo(recipe: BrewRecipe) -> some View {
        HStack(spacing: 14) {
            InfoCard(label: settings.t("results.grind"),  value: settings.t("results.grindValue"))
            InfoCard(label: settings.t("results.filter"), value: settings.t("results.filterValue"))
        }
    }
}

#Preview {
    let vm = BrewViewModel()
    vm.waterInput = "400"
    vm.calculate()
    return NavigationStack {
        ResultsView()
            .environmentObject(vm)
            .environmentObject(HistoryStore())
            .environmentObject(SettingsStore())
    }
}
