import SwiftUI

struct ProfileEditorView: View {
    @EnvironmentObject var profileStore: ProfileStore
    @EnvironmentObject var settings:     SettingsStore
    @Environment(\.dismiss) private var dismiss

    let existing: BrewProfile?
    var onSaved: ((BrewProfile) -> Void)? = nil

    @State private var profile: BrewProfile

    init(existing: BrewProfile? = nil, onSaved: ((BrewProfile) -> Void)? = nil) {
        self.existing = existing
        self.onSaved  = onSaved
        _profile = State(initialValue: existing ?? BrewProfile(name: ""))
    }

    private var isNew: Bool  { existing == nil }
    private var canSave: Bool { !profile.name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                // ── Name ──────────────────────────────────
                Section {
                    TextField(settings.t("profile.namePlaceholder"), text: $profile.name)
                        .font(.brewBody)
                } header: {
                    Text(settings.t("profile.name"))
                }

                // ── Recipe ────────────────────────────────
                Section {
                    HStack {
                        Text(settings.t("profile.ratio"))
                            .font(.brewBody)
                        Spacer()
                        Text(profile.ratioLabel)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.brewBrown)
                            .frame(minWidth: 44, alignment: .trailing)
                        Stepper("",
                                value: $profile.ratio,
                                in: 10...20,
                                step: 0.5)
                            .labelsHidden()
                    }

                    Toggle(isOn: $profile.isIced) {
                        HStack(spacing: 8) {
                            Image(systemName: "snowflake")
                                .foregroundColor(Color(red: 0.2, green: 0.5, blue: 0.75))
                            Text(settings.t("profile.iced"))
                                .font(.brewBody)
                        }
                    }
                    .tint(Color(red: 0.2, green: 0.5, blue: 0.75))

                    if profile.isIced {
                        Text(settings.t("profile.icedNote"))
                            .font(.brewCaption)
                            .foregroundColor(.brewSecondary)
                    }
                } header: {
                    Text(settings.t("profile.recipe"))
                }

                // ── Water ─────────────────────────────────
                Section {
                    HStack {
                        Text(settings.t("profile.temperature"))
                            .font(.brewBody)
                        Spacer()
                        Text(profile.tempLabel)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.brewBrown)
                            .frame(minWidth: 44, alignment: .trailing)
                        Stepper("",
                                value: $profile.waterTempC,
                                in: 80...100,
                                step: 1)
                            .labelsHidden()
                    }
                } header: {
                    Text(settings.t("profile.water"))
                } footer: {
                    Text(settings.t("profile.tempNote"))
                }

                // ── Bloom ─────────────────────────────────
                Section {
                    HStack {
                        Text(settings.t("profile.bloomDuration"))
                            .font(.brewBody)
                        Spacer()
                        Text(profile.bloomLabel)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.brewBrown)
                            .frame(minWidth: 44, alignment: .trailing)
                        Stepper("",
                                value: $profile.bloomDuration,
                                in: 20...60,
                                step: 5)
                            .labelsHidden()
                    }

                    HStack {
                        Text(settings.t("profile.bloomWater"))
                            .font(.brewBody)
                        Spacer()
                        Text(String(format: settings.t("profile.coffeeMultiplier"),
                                    profile.bloomMultiplier))
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.brewBrown)
                            .frame(minWidth: 80, alignment: .trailing)
                        Stepper("",
                                value: $profile.bloomMultiplier,
                                in: 1.5...4.0,
                                step: 0.5)
                            .labelsHidden()
                    }
                } header: {
                    Text(settings.t("profile.bloom"))
                } footer: {
                    Text(settings.t("profile.bloomNote"))
                }

                // ── Notes ─────────────────────────────────
                Section {
                    TextField(settings.t("profile.notesPlaceholder"),
                              text: $profile.notes, axis: .vertical)
                        .font(.brewBody)
                        .lineLimit(3...6)
                } header: {
                    Text(settings.t("profile.notes"))
                }

                // ── Preview card ──────────────────────────
                Section {
                    profilePreview
                } header: {
                    Text(settings.t("profile.preview"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.brewBackground.ignoresSafeArea())
            .navigationTitle(isNew
                             ? settings.t("profile.newTitle")
                             : settings.t("profile.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(settings.t("profile.cancel")) { dismiss() }
                        .foregroundColor(.brewSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(settings.t("profile.save")) {
                        profileStore.save(profile)
                        onSaved?(profile)
                        dismiss()
                    }
                    .font(.brewHeadline)
                    .foregroundColor(canSave ? .brewBrown : .brewSecondary)
                    .disabled(!canSave)
                }
            }
        }
    }

    // MARK: - Preview card

    private var profilePreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: profile.isIced ? "snowflake" : "cup.and.saucer.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(profile.isIced
                                     ? Color(red: 0.2, green: 0.5, blue: 0.75)
                                     : .brewBrown)
                Text(profile.name.isEmpty
                     ? settings.t("profile.namePlaceholder")
                     : profile.name)
                    .font(.brewHeadline)
                    .foregroundColor(profile.name.isEmpty ? .brewSecondary : .brewText)
            }

            HStack(spacing: 16) {
                statPill(label: settings.t("input.ratio"),       value: profile.ratioLabel)
                statPill(label: settings.t("profile.temperature"), value: profile.tempLabel)
                statPill(label: settings.t("profile.bloom"),      value: profile.bloomLabel)
            }

            if !profile.notes.isEmpty {
                Text(profile.notes)
                    .font(.brewCaption)
                    .foregroundColor(.brewSecondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }

    private func statPill(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.system(size: 10, design: .rounded))
                .foregroundColor(.brewSecondary)
                .textCase(.uppercase)
                .tracking(0.4)
            Text(value)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(.brewText)
        }
    }
}

#Preview {
    ProfileEditorView()
        .environmentObject(ProfileStore())
        .environmentObject(SettingsStore())
}
