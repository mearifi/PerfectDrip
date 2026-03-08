import SwiftUI

struct HomeView: View {
    @EnvironmentObject var vm:           BrewViewModel
    @EnvironmentObject var history:      HistoryStore
    @EnvironmentObject var profileStore: ProfileStore
    @EnvironmentObject var beanStore:    BeanStore
    @EnvironmentObject var settings:     SettingsStore

    @State private var showInput      = false
    @State private var showHistory    = false
    @State private var showBeanStash  = false
    @State private var showNewProfile = false
    @State private var showSettings   = false
    @State private var editingProfile: BrewProfile? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                Color.brewBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        headerSection
                            .padding(.bottom, 28)

                        profilesSection
                            .padding(.bottom, 28)

                        VStack(spacing: 14) {
                            modeButton(title: settings.t("home.brewByWater"),
                                       subtitle: settings.t("home.brewByWaterSub"),
                                       icon: "drop.fill", mode: .water)
                            modeButton(title: settings.t("home.brewByCups"),
                                       subtitle: settings.t("home.brewByCupsSub"),
                                       icon: "person.2.fill", mode: .people)
                        }
                        .padding(.horizontal, 24)

                        // Bean Stash entry
                        beanStashButton
                            .padding(.horizontal, 24)
                            .padding(.top, 14)

                        // History link
                        if !history.sessions.isEmpty {
                            Button { showHistory = true } label: {
                                Label(
                                    "\(settings.t("home.history")) (\(history.sessions.count))",
                                    systemImage: "clock.arrow.circlepath"
                                )
                                .font(.brewBody)
                                .foregroundColor(.brewSecondary)
                            }
                            .padding(.top, 16)
                        }

                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationDestination(isPresented: $showInput) { InputView() }
            .sheet(isPresented: $showHistory)    { HistoryView() }
            .sheet(isPresented: $showBeanStash)  { BeanStashView() }
            .sheet(isPresented: $showNewProfile) { ProfileEditorView() }
            .sheet(isPresented: $showSettings)   { SettingsView() }
            .sheet(item: $editingProfile) { profile in ProfileEditorView(existing: profile) }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(.brewSecondary)
                    }
                    .accessibilityLabel(settings.t("home.settings"))
                }
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("☕").font(.system(size: 56)).padding(.top, 52)
            Text(settings.t("app.name"))
                .font(.brewLargeTitle).foregroundColor(.brewText)
            Text(settings.t("app.tagline"))
                .font(.brewBody).foregroundColor(.brewSecondary)
        }
    }

    // MARK: - Profiles section

    private var profilesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(settings.t("home.myProfiles"))
                    .font(.brewCaption).foregroundColor(.brewSecondary)
                    .textCase(.uppercase).tracking(0.8)
                Spacer()
                Button {
                    showNewProfile = true
                } label: {
                    Label(settings.t("home.new"), systemImage: "plus")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(.brewBrown)
                }
            }
            .padding(.horizontal, 24)

            if profileStore.profiles.isEmpty {
                Button { showNewProfile = true } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22)).foregroundColor(.brewBrown)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(settings.t("home.createFirst"))
                                .font(.brewHeadline).foregroundColor(.brewText)
                            Text(settings.t("home.createFirstSub"))
                                .font(.brewCaption).foregroundColor(.brewSecondary)
                        }
                        Spacer()
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.brewBrown.opacity(0.3),
                                          style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                    )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(profileStore.profiles) { profile in
                            profileCard(profile)
                        }
                        // "+" card
                        Button { showNewProfile = true } label: {
                            VStack(spacing: 8) {
                                Image(systemName: "plus")
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundColor(.brewBrown)
                                Text(settings.t("home.new"))
                                    .font(.brewCaption).foregroundColor(.brewBrown)
                            }
                            .frame(width: 80, height: 150)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(Color.brewBrown.opacity(0.3),
                                                  style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private func profileCard(_ profile: BrewProfile) -> some View {
        let accent = profile.isIced
            ? Color(red: 0.2, green: 0.5, blue: 0.75)
            : Color.brewBrown

        return Button {
            vm.selectProfile(profile)
            vm.inputMode = .water
            showInput = true
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: profile.isIced ? "snowflake" : "cup.and.saucer.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(accent)
                    Spacer()
                }

                Text(profile.name)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(.brewText)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer()

                VStack(alignment: .leading, spacing: 4) {
                    statRow(icon: "scalemass",   value: profile.ratioLabel)
                    statRow(icon: "thermometer", value: profile.tempLabel)
                    statRow(icon: "timer",       value: "\(profile.bloomLabel) bloom")
                }
            }
            .padding(14)
            .frame(width: 140, height: 150)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.brewCard)
                    .shadow(color: accent.opacity(0.15), radius: 6, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(accent.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button { editingProfile = profile } label: {
                Label(settings.t("profile.edit"), systemImage: "pencil")
            }
            Button(role: .destructive) {
                profileStore.delete(profile)
            } label: {
                Label(settings.t("profile.delete"), systemImage: "trash")
            }
        }
    }

    private func statRow(icon: String, value: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10)).foregroundColor(.brewSecondary)
            Text(value)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(.brewSecondary)
        }
    }

    // MARK: - Bean Stash Button

    private var beanStashButton: some View {
        Button { showBeanStash = true } label: {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.brewBrown.opacity(0.12))
                        .frame(width: 48, height: 48)
                    Image(systemName: "bag.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.brewBrown)
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(settings.t("bean.stash"))
                            .font(.brewHeadline).foregroundColor(.brewText)
                        if !beanStore.beans.isEmpty {
                            Text("\(beanStore.beans.count)")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.brewBrown))
                        }
                    }
                    Text(settings.t("bean.stashSub"))
                        .font(.brewCaption).foregroundColor(.brewSecondary)
                }
                Spacer()
                Image(systemName: "chevron.forward")
                    .font(.system(size: 14, weight: .semibold)).foregroundColor(.brewSecondary)
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.brewCard)
                    .shadow(color: .brewBrown.opacity(0.1), radius: 6, y: 3)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Mode button

    private func modeButton(title: String, subtitle: String,
                            icon: String, mode: InputMode) -> some View {
        Button {
            vm.clearProfile()
            vm.inputMode = mode
            showInput = true
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    Circle().fill(Color.brewBrown.opacity(0.12)).frame(width: 48, height: 48)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold)).foregroundColor(.brewBrown)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.brewHeadline).foregroundColor(.brewText)
                    Text(subtitle).font(.brewCaption).foregroundColor(.brewSecondary)
                }
                Spacer()
                Image(systemName: "chevron.forward")
                    .font(.system(size: 14, weight: .semibold)).foregroundColor(.brewSecondary)
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.brewCard)
                    .shadow(color: .brewBrown.opacity(0.1), radius: 6, y: 3)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomeView()
        .environmentObject(BrewViewModel())
        .environmentObject(HistoryStore())
        .environmentObject(ProfileStore())
        .environmentObject(BeanStore())
        .environmentObject(SettingsStore())
}
