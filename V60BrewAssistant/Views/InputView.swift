import SwiftUI

struct InputView: View {
    @EnvironmentObject var vm:       BrewViewModel
    @EnvironmentObject var settings: SettingsStore
    @Environment(\.dismiss) private var dismiss

    @State private var navigateToResults = false
    @FocusState private var waterFieldFocused: Bool

    var body: some View {
        ZStack {
            Color.brewBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Active profile banner
                    if let profile = vm.activeProfile {
                        profileBanner(profile)
                    }

                    // Input section
                    inputSection.padding(.top, 8)

                    // Ratio picker — hidden when profile is active
                    if vm.activeProfile == nil {
                        ratioSection
                    }

                    // Live ice breakdown
                    if vm.effectiveIsIced {
                        icedPreviewBanner
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    // Calculate button
                    Button {
                        vm.calculate()
                        waterFieldFocused = false
                        navigateToResults = true
                    } label: {
                        Text(settings.t("input.calculate"))
                    }
                    .buttonStyle(BrewPrimaryButtonStyle(isEnabled: vm.canCalculate))
                    .disabled(!vm.canCalculate)
                    .padding(.top, 8)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle(vm.inputMode == .water
                         ? settings.t("input.titleWater")
                         : settings.t("input.titleCups"))
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(isPresented: $navigateToResults) { ResultsView() }
        .onAppear { waterFieldFocused = vm.inputMode == .water }
    }

    // MARK: - Profile banner

    private func profileBanner(_ profile: BrewProfile) -> some View {
        let accent = profile.isIced
            ? Color(red: 0.2, green: 0.5, blue: 0.75)
            : Color.brewBrown

        return HStack(spacing: 12) {
            Image(systemName: profile.isIced ? "snowflake" : "person.crop.circle.badge.checkmark")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(accent)

            VStack(alignment: .leading, spacing: 1) {
                Text(settings.t("input.profileActive"))
                    .font(.brewCaption)
                    .foregroundColor(accent)
                    .textCase(.uppercase)
                    .tracking(0.6)
                Text(profile.name)
                    .font(.brewHeadline)
                    .foregroundColor(.brewText)
                Text("\(profile.ratioLabel) · \(profile.tempLabel) · \(profile.bloomLabel) bloom")
                    .font(.brewCaption)
                    .foregroundColor(.brewSecondary)
            }

            Spacer()

            Button {
                withAnimation { vm.clearProfile() }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.brewSecondary)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(accent.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(accent.opacity(0.25), lineWidth: 1)
                )
        )
    }

    // MARK: - Input section

    @ViewBuilder
    private var inputSection: some View {
        if vm.inputMode == .water {
            waterInputSection
        } else {
            peopleInputSection
        }
    }

    private var waterInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(settings.t("input.waterAmount"))
                .font(.brewCaption).foregroundColor(.brewSecondary)
                .textCase(.uppercase).tracking(0.8)

            HStack(alignment: .center, spacing: 0) {
                TextField(settings.t("input.waterPlaceholder"), text: $vm.waterInput)
                    .font(.system(size: 32, weight: .light, design: .rounded))
                    .foregroundColor(.brewText)
                    .keyboardType(.numberPad)
                    .focused($waterFieldFocused)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("g")
                    .font(.system(size: 24, weight: .regular, design: .rounded))
                    .foregroundColor(.brewSecondary)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.brewInputBg)
                    .shadow(color: .brewBrown.opacity(0.08), radius: 4)
            )

            if let error = vm.waterValidationError {
                Text(error).font(.brewCaption).foregroundColor(.red).padding(.leading, 4)
            } else {
                Text(settings.t("input.waterRange"))
                    .font(.brewCaption).foregroundColor(.brewSecondary).padding(.leading, 4)
            }

            HStack(spacing: 10) {
                ForEach([200, 400, 600, 800], id: \.self) { amount in
                    Button("\(amount)g") { vm.waterInput = "\(amount)" }
                        .font(.brewCaption)
                        .foregroundColor(vm.waterInput == "\(amount)" ? .white : .brewBrown)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(vm.waterInput == "\(amount)"
                                      ? Color.brewBrown : Color.brewBrown.opacity(0.1))
                        )
                }
            }
            .padding(.top, 4)
        }
    }

    private var peopleInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(settings.t("input.cups"))
                .font(.brewCaption).foregroundColor(.brewSecondary)
                .textCase(.uppercase).tracking(0.8)

            HStack(spacing: 0) {
                Button {
                    if vm.peopleCount > 1 { vm.peopleCount -= 1 }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(vm.peopleCount > 1 ? .brewBrown : .brewSecondary.opacity(0.4))
                        .frame(width: 52, height: 52)
                }

                Spacer()
                VStack(spacing: 2) {
                    Text("\(vm.peopleCount)")
                        .font(.system(size: 48, weight: .light, design: .rounded))
                        .foregroundColor(.brewText)
                    Text(vm.peopleCount == 1
                         ? settings.t("input.person")
                         : settings.t("input.people"))
                        .font(.brewCaption).foregroundColor(.brewSecondary)
                }
                Spacer()

                Button {
                    if vm.peopleCount < 6 { vm.peopleCount += 1 }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(vm.peopleCount < 6 ? .brewBrown : .brewSecondary.opacity(0.4))
                        .frame(width: 52, height: 52)
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.brewInputBg)
                    .shadow(color: .brewBrown.opacity(0.08), radius: 4)
            )

            // Reference table (uses effective ratio)
            VStack(spacing: 0) {
                HStack {
                    Text(settings.t("input.peopleHeader"))
                        .font(.brewCaption).foregroundColor(.brewSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(settings.t("input.waterHeader"))
                        .font(.brewCaption).foregroundColor(.brewSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                    Text(settings.t("input.coffeeHeader"))
                        .font(.brewCaption).foregroundColor(.brewSecondary)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(.horizontal, 12).padding(.vertical, 8)

                Divider().background(Color.brewSeparator)

                ForEach(1...6, id: \.self) { n in
                    let w = n * 200
                    let c = Double(w) / vm.effectiveRatioValue
                    HStack {
                        Text("\(n)").frame(maxWidth: .infinity, alignment: .leading)
                        Text("\(w)g").frame(maxWidth: .infinity, alignment: .center)
                        Text(String(format: "%.1fg", c))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                    .font(vm.peopleCount == n ? .brewHeadline : .brewBody)
                    .foregroundColor(vm.peopleCount == n ? .brewBrown : .brewText)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(vm.peopleCount == n ? Color.brewBrown.opacity(0.08) : Color.clear)
                    .onTapGesture { vm.peopleCount = n }

                    if n < 6 { Divider().background(Color.brewSeparator) }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.brewCard)
                    .shadow(color: .brewBrown.opacity(0.06), radius: 3)
            )
        }
    }

    // MARK: - Iced preview banner

    private var icedPreviewBanner: some View {
        let iceBlue = Color(red: 0.2, green: 0.5, blue: 0.75)

        let hotWater: Double? = {
            if vm.inputMode == .water, let w = Double(vm.waterInput), w >= 200 {
                return (w * 0.60).rounded()
            } else if vm.inputMode == .people {
                return (Double(vm.peopleCount) * 200 * 0.60).rounded()
            }
            return nil
        }()

        let ice: Double? = {
            if vm.inputMode == .water, let w = Double(vm.waterInput), w >= 200 {
                return w - (w * 0.60).rounded()
            } else if vm.inputMode == .people {
                let total = Double(vm.peopleCount) * 200
                return total - (total * 0.60).rounded()
            }
            return nil
        }()

        return Group {
            if let hw = hotWater, let ic = ice {
                HStack(spacing: 12) {
                    Image(systemName: "snowflake")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(iceBlue)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(settings.t("input.icedBreakdown"))
                            .font(.brewCaption).foregroundColor(iceBlue)
                            .textCase(.uppercase).tracking(0.6)
                        HStack(spacing: 16) {
                            Label("\(Int(hw))g \(settings.t("input.hotWater"))",
                                  systemImage: "drop.fill")
                            Label("\(Int(ic))g \(settings.t("input.ice"))",
                                  systemImage: "cube.fill")
                        }
                        .font(.brewHeadline).foregroundColor(.brewText)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(iceBlue.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(iceBlue.opacity(0.25), lineWidth: 1)
                        )
                )
            }
        }
    }

    // MARK: - Ratio section (shown only when no profile is active)

    private var ratioSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(settings.t("input.ratio"))
                .font(.brewCaption).foregroundColor(.brewSecondary)
                .textCase(.uppercase).tracking(0.8)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(BrewRatio.allCases) { ratio in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            vm.selectedRatio = ratio
                        }
                    } label: {
                        HStack(spacing: 6) {
                            if ratio.isIced {
                                Image(systemName: "snowflake")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            VStack(spacing: 2) {
                                Text(ratio.shortLabel).font(.brewHeadline)
                                Text(ratioDescription(ratio))
                                    .font(.system(size: 11, weight: .regular, design: .rounded))
                            }
                        }
                        .foregroundColor(vm.selectedRatio == ratio ? .white : .brewBrown)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(vm.selectedRatio == ratio
                                      ? (ratio.isIced
                                         ? Color(red: 0.2, green: 0.5, blue: 0.75)
                                         : Color.brewBrown)
                                      : (ratio.isIced
                                         ? Color(red: 0.2, green: 0.5, blue: 0.75).opacity(0.1)
                                         : Color.brewBrown.opacity(0.1)))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func ratioDescription(_ ratio: BrewRatio) -> String {
        switch ratio {
        case .iced:     return settings.t("input.ratioIced")
        case .strong:   return settings.t("input.ratioStrong")
        case .standard: return settings.t("input.ratioStandard")
        case .light:    return settings.t("input.ratioLight")
        }
    }
}

#Preview {
    NavigationStack {
        InputView()
            .environmentObject(BrewViewModel())
            .environmentObject(HistoryStore())
            .environmentObject(ProfileStore())
            .environmentObject(SettingsStore())
    }
}
