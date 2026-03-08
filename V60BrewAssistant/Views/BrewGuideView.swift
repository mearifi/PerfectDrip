import SwiftUI

struct BrewGuideView: View {
    @EnvironmentObject var vm:        BrewViewModel
    @EnvironmentObject var history:   HistoryStore
    @EnvironmentObject var beanStore: BeanStore
    @EnvironmentObject var settings:  SettingsStore
    @Environment(\.dismiss) private var dismiss

    @State private var showRatingSheet = false
    @State private var savedSession: BrewSession?
    @State private var showStopAlert = false
    @State private var pourNowVisible = false

    var body: some View {
        ZStack {
            Color.brewBackground.ignoresSafeArea()

            switch vm.phase {
            case .idle:     readyView
            case .running:  runningView
            case .complete: completeView
            }
        }
        .navigationTitle(settings.t("guide.title"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(vm.phase != .idle)
        .toolbar {
            if case .running = vm.phase {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(settings.t("guide.stop")) { showStopAlert = true }
                        .foregroundColor(.red)
                }
            }
        }
        .alert(settings.t("guide.stopAlert"), isPresented: $showStopAlert) {
            Button(settings.t("guide.stop"), role: .destructive) { vm.stopBrew() }
            Button(settings.t("guide.continue"), role: .cancel) {}
        } message: {
            Text(settings.t("guide.stopAlertMsg"))
        }
        .sheet(isPresented: $showRatingSheet) {
            if let session = savedSession {
                RatingSheet(session: session, settings: settings, beanStore: beanStore) { stars, beanId in
                    history.rate(session, stars: stars)
                    if let beanId { history.linkBean(beanId, to: session) }
                    showRatingSheet = false
                }
            }
        }
        .onChange(of: vm.currentStageIndex) { _ in
            guard case .running = vm.phase else { return }
            pourNowVisible = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation(.easeOut(duration: 0.4)) { pourNowVisible = false }
            }
        }
    }

    // MARK: - Ready View

    private var readyView: some View {
        VStack(spacing: 28) {
            Spacer()

            VStack(spacing: 16) {
                Image(systemName: "cup.and.saucer.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.brewBrown)

                if let recipe = vm.recipe {
                    VStack(spacing: 6) {
                        Text(settings.t("guide.readyTitle"))
                            .font(.brewTitle)
                            .foregroundColor(.brewText)
                        Text("\(recipe.formattedWater) \(settings.t("results.water")) · \(recipe.formattedCoffee) \(settings.t("results.coffee"))")
                            .font(.brewBody)
                            .foregroundColor(.brewSecondary)
                    }
                }
            }

            VStack(spacing: 10) {
                checklistRow(icon: "checkmark.circle.fill", text: settings.t("guide.checklist1"))
                checklistRow(icon: "checkmark.circle.fill", text: settings.t("guide.checklist2"))
                checklistRow(icon: "checkmark.circle.fill", text: settings.t("guide.checklist3"))
                if let recipe = vm.recipe, let ice = recipe.formattedIce {
                    checklistRow(icon: "snowflake",
                                 text: String(format: settings.t("guide.checklistIce"), ice))
                }
                checklistRow(icon: "checkmark.circle.fill", text: settings.t("guide.checklist4"))
            }
            .padding(.horizontal, 24)

            if let recipe = vm.recipe {
                schedulePreviewCard(recipe: recipe)
                    .padding(.horizontal, 24)
            }

            Spacer()

            Button { vm.startBrew() } label: {
                Label(settings.t("guide.startTimer"), systemImage: "play.fill")
            }
            .buttonStyle(BrewPrimaryButtonStyle())
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
    }

    private func checklistRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.brewTan)
                .font(.system(size: 18))
            Text(text)
                .font(.brewBody)
                .foregroundColor(.brewText)
            Spacer()
        }
        .padding(.horizontal, 4)
    }

    private func schedulePreviewCard(recipe: BrewRecipe) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(settings.t("guide.schedule"))
                .font(.brewCaption)
                .foregroundColor(.brewSecondary)
                .textCase(.uppercase)
                .tracking(0.8)
                .padding(.bottom, 10)

            ForEach(Array(recipe.stages.enumerated()), id: \.element.id) { idx, stage in
                HStack(spacing: 12) {
                    Text(stage.formattedTriggerTime)
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundColor(.brewBrown)
                        .frame(width: 36, alignment: .leading)

                    Text(settings.localizedStageName(stage.name))
                        .font(.brewBody)
                        .foregroundColor(.brewText)

                    Spacer()

                    Text("→ \(stage.formattedTarget)")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.brewSecondary)
                }
                .padding(.vertical, 6)

                if idx < recipe.stages.count - 1 {
                    Divider().background(Color.brewSeparator)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.brewCard)
                .shadow(color: .brewBrown.opacity(0.08), radius: 4, y: 2)
        )
    }

    // MARK: - Running View

    private var runningView: some View {
        ScrollView {
            VStack(spacing: 16) {
                timerHeader

                if pourNowVisible {
                    pourNowBanner
                        .transition(.scale.combined(with: .opacity))
                }

                if let stage = vm.currentStage, let recipe = vm.recipe {
                    currentStageCard(stage: stage, recipe: recipe)
                }

                if let recipe = vm.recipe {
                    liveScheduleCard(recipe: recipe)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
            .animation(.easeInOut(duration: 0.3), value: pourNowVisible)
        }
    }

    private var timerHeader: some View {
        VStack(spacing: 10) {
            Text(vm.elapsedFormatted)
                .font(.brewTimer)
                .foregroundColor(.brewText)
                .monospacedDigit()

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.brewSeparator).frame(height: 5)
                    Capsule()
                        .fill(Color.brewBrown)
                        .frame(width: geo.size.width * vm.overallProgress, height: 5)
                        .animation(.linear(duration: 0.1), value: vm.overallProgress)
                }
            }
            .frame(height: 5)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 12)
    }

    private var pourNowBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "drop.fill")
                .font(.system(size: 16, weight: .bold))
            Text(settings.t("guide.pourNow"))
                .font(.system(size: 18, weight: .bold, design: .rounded))
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.brewBrown)
        )
    }

    private func currentStageCard(stage: PourStage, recipe: BrewRecipe) -> some View {
        VStack(spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(settings.localizedStageName(stage.name))
                        .font(.brewTitle)
                        .foregroundColor(.brewBrown)
                    Text(settings.localizedStageInstruction(stage.name, isIced: recipe.isIced))
                        .font(.brewCaption)
                        .foregroundColor(.brewSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 12)

                VStack(spacing: 2) {
                    Text(vm.stageTimeRemainingFormatted)
                        .font(.system(size: 20, weight: .semibold, design: .monospaced))
                        .foregroundColor(.brewText)
                        .monospacedDigit()
                    Text(settings.t("guide.remaining"))
                        .font(.system(size: 10, design: .rounded))
                        .foregroundColor(.brewSecondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.brewBrown.opacity(0.1))
                )
            }

            Divider().background(Color.brewSeparator)

            HStack(spacing: 16) {
                waterProgressArc(stage: stage, recipe: recipe)

                VStack(alignment: .leading, spacing: 4) {
                    Text(settings.t("results.pourTo"))
                        .font(.brewCaption)
                        .foregroundColor(.brewSecondary)
                        .textCase(.uppercase)
                        .tracking(0.8)
                    Text(stage.formattedTarget)
                        .font(.system(size: 42, weight: .light, design: .rounded))
                        .foregroundColor(.brewText)

                    if let next = vm.nextStage {
                        Text(String(format: settings.t("guide.nextStage"),
                                    settings.localizedStageName(next.name),
                                    next.formattedTriggerTime))
                            .font(.brewCaption)
                            .foregroundColor(.brewSecondary)
                    } else {
                        Text(settings.t("guide.finalPour"))
                            .font(.brewCaption)
                            .foregroundColor(.brewSecondary)
                    }
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.brewSeparator).frame(height: 6)
                    Capsule()
                        .fill(Color.brewBrown.opacity(0.7))
                        .frame(width: geo.size.width * vm.stageProgress, height: 6)
                        .animation(.linear(duration: 0.1), value: vm.stageProgress)
                }
            }
            .frame(height: 6)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.brewCard)
                .shadow(color: .brewBrown.opacity(0.1), radius: 6, y: 3)
        )
    }

    private func waterProgressArc(stage: PourStage, recipe: BrewRecipe) -> some View {
        let total    = recipe.brewingWaterGrams
        let progress = stage.cumulativeTarget / total

        return ZStack {
            Circle()
                .stroke(Color.brewSeparator, lineWidth: 8)
                .frame(width: 90, height: 90)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.brewBrown, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .frame(width: 90, height: 90)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.4), value: progress)
            VStack(spacing: 1) {
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.brewText)
                Text(settings.t("guide.water"))
                    .font(.system(size: 10, design: .rounded))
                    .foregroundColor(.brewSecondary)
            }
        }
    }

    private func liveScheduleCard(recipe: BrewRecipe) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(settings.t("guide.schedule"))
                .font(.brewCaption)
                .foregroundColor(.brewSecondary)
                .textCase(.uppercase)
                .tracking(0.8)
                .padding(.bottom, 10)

            ForEach(Array(recipe.stages.enumerated()), id: \.element.id) { idx, stage in
                let isDone    = idx < vm.currentStageIndex
                let isCurrent = idx == vm.currentStageIndex

                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(isDone ? Color.brewBrown :
                                  isCurrent ? Color.brewBrown.opacity(0.9) :
                                  Color.brewSeparator)
                            .frame(width: 26, height: 26)

                        if isDone {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white)
                        } else if isCurrent {
                            Image(systemName: "drop.fill")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                        } else {
                            Text("\(idx + 1)")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundColor(.brewSecondary)
                        }
                    }

                    Text(stage.formattedTriggerTime)
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundColor(isCurrent ? .brewBrown : isDone ? .brewSecondary : .brewText)
                        .frame(width: 36, alignment: .leading)

                    Text(settings.localizedStageName(stage.name))
                        .font(isCurrent ? .brewHeadline : .brewBody)
                        .foregroundColor(isCurrent ? .brewBrown : isDone ? .brewSecondary : .brewText)

                    Spacer()

                    Text(stage.formattedTarget)
                        .font(.system(size: 13, weight: isCurrent ? .semibold : .regular,
                                      design: .rounded))
                        .foregroundColor(isCurrent ? .brewBrown : .brewSecondary)

                    if isCurrent {
                        Text(settings.t("guide.now"))
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.brewBrown))
                    }
                }
                .padding(.vertical, 8)
                .animation(.easeInOut, value: vm.currentStageIndex)

                if idx < recipe.stages.count - 1 {
                    HStack {
                        Rectangle()
                            .fill(idx < vm.currentStageIndex ? Color.brewBrown : Color.brewSeparator)
                            .frame(width: 2, height: 12)
                            .padding(.leading, 12)
                        Spacer()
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

    // MARK: - Complete View

    private var completeView: some View {
        VStack(spacing: 32) {
            Spacer()
            VStack(spacing: 16) {
                Text("☕").font(.system(size: 72))
                Text(settings.t("guide.complete"))
                    .font(.brewLargeTitle).foregroundColor(.brewText)
                Text(vm.elapsedFormatted)
                    .font(.brewTitle).foregroundColor(.brewSecondary)
            }
            Text(settings.t("guide.drawdown"))
                .font(.brewBody).foregroundColor(.brewSecondary)
                .multilineTextAlignment(.center).padding(.horizontal, 40)
            Spacer()
            VStack(spacing: 12) {
                Button {
                    if let recipe = vm.recipe {
                        let session = BrewSession(recipe: recipe)
                        history.save(session)
                        savedSession = session
                        showRatingSheet = true
                    }
                } label: {
                    Label(settings.t("guide.rateBrew"), systemImage: "star.fill")
                }
                .buttonStyle(BrewPrimaryButtonStyle())

                Button { vm.resetBrew(); dismiss() } label: {
                    Text(settings.t("guide.done"))
                }
                .buttonStyle(BrewSecondaryButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }
}

// MARK: - Rating Sheet

private struct RatingSheet: View {
    let session:   BrewSession
    let settings:  SettingsStore
    let beanStore: BeanStore
    let onRate: (Int, UUID?) -> Void

    @State private var stars          = 0
    @State private var selectedBeanId: UUID? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    // Stars
                    VStack(spacing: 16) {
                        Text(settings.t("guide.howWas"))
                            .font(.brewTitle).foregroundColor(.brewText)
                        StarRatingView(rating: $stars)
                    }

                    Divider()
                        .background(Color.brewSeparator)
                        .padding(.horizontal, 24)

                    // Bean picker
                    VStack(alignment: .leading, spacing: 12) {
                        Text(settings.t("bean.linkBean"))
                            .font(.brewCaption)
                            .foregroundColor(.brewSecondary)
                            .textCase(.uppercase)
                            .tracking(0.8)
                            .padding(.horizontal, 24)

                        if beanStore.beans.isEmpty {
                            Text(settings.t("bean.noBeans"))
                                .font(.brewBody)
                                .foregroundColor(.brewSecondary)
                                .padding(.horizontal, 24)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    // None chip
                                    beanChip(id: nil, label: settings.t("bean.noBean"))

                                    ForEach(beanStore.beans) { bean in
                                        beanChip(
                                            id: bean.id,
                                            label: bean.roaster.isEmpty
                                                ? bean.displayName
                                                : "\(bean.roaster) · \(bean.displayName)"
                                        )
                                    }
                                }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 4)
                            }
                        }
                    }

                    // Actions
                    VStack(spacing: 12) {
                        Button(settings.t("guide.saveRating")) { onRate(stars, selectedBeanId) }
                            .buttonStyle(BrewPrimaryButtonStyle(isEnabled: stars > 0))
                            .disabled(stars == 0)
                            .padding(.horizontal, 24)

                        Button(settings.t("guide.skip")) { onRate(0, nil) }
                            .font(.brewBody).foregroundColor(.brewSecondary)
                    }
                }
                .padding(.top, 32)
                .padding(.bottom, 24)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.brewBackground.ignoresSafeArea())
            .navigationTitle(settings.t("guide.rateTitle"))
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func beanChip(id: UUID?, label: String) -> some View {
        let isSelected = selectedBeanId == id
        return Button {
            selectedBeanId = id
        } label: {
            HStack(spacing: 6) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                }
                Text(label)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .lineLimit(1)
            }
            .foregroundColor(isSelected ? .white : .brewText)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? Color.brewBrown : Color.brewCard)
                    .shadow(color: .brewBrown.opacity(isSelected ? 0.2 : 0.06), radius: 4, y: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    let vm = BrewViewModel()
    vm.waterInput = "400"
    vm.calculate()
    return NavigationStack {
        BrewGuideView()
            .environmentObject(vm)
            .environmentObject(HistoryStore())
            .environmentObject(BeanStore())
            .environmentObject(SettingsStore())
    }
}
