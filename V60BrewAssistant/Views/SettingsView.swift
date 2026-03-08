import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: SettingsStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.brewBackground.ignoresSafeArea()

                Form {
                    // ── Appearance ────────────────────────────────
                    Section {
                        Toggle(isOn: $settings.isDarkMode) {
                            HStack(spacing: 12) {
                                iconBubble(systemName: settings.isDarkMode ? "moon.fill" : "sun.max.fill",
                                           color: settings.isDarkMode ? .indigo : .orange)
                                Text(settings.t("settings.darkMode"))
                                    .font(.brewBody)
                                    .foregroundColor(.brewText)
                            }
                        }
                        .tint(.brewBrown)
                    } header: {
                        Text(settings.t("settings.appearance"))
                            .font(.brewCaption)
                            .foregroundColor(.brewSecondary)
                    }

                    // ── Language ──────────────────────────────────
                    Section {
                        languageRow(code: "en",  label: settings.t("settings.english"),
                                    flag: "🇬🇧")
                        languageRow(code: "ar",  label: settings.t("settings.arabic"),
                                    flag: "🇸🇦")
                    } header: {
                        Text(settings.t("settings.language"))
                            .font(.brewCaption)
                            .foregroundColor(.brewSecondary)
                    }

                    // ── About ─────────────────────────────────────
                    Section {
                        HStack {
                            iconBubble(systemName: "cup.and.saucer.fill", color: .brewBrown)
                            Text(settings.t("app.name"))
                                .font(.brewBody).foregroundColor(.brewText)
                            Spacer()
                            Text("v1.0")
                                .font(.brewCaption).foregroundColor(.brewSecondary)
                        }
                    } header: {
                        Text(settings.t("settings.about"))
                            .font(.brewCaption)
                            .foregroundColor(.brewSecondary)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(settings.t("settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(settings.t("guide.done")) { dismiss() }
                        .font(.brewHeadline)
                        .foregroundColor(.brewBrown)
                }
            }
        }
    }

    // MARK: - Helpers

    private func languageRow(code: String, label: String, flag: String) -> some View {
        Button {
            withAnimation(.spring(response: 0.3)) {
                settings.appLanguage = code
            }
        } label: {
            HStack(spacing: 14) {
                Text(flag)
                    .font(.system(size: 24))
                    .frame(width: 36, height: 36)
                    .background(
                        Circle().fill(Color.brewBrown.opacity(0.08))
                    )
                Text(label)
                    .font(.brewBody)
                    .foregroundColor(.brewText)
                Spacer()
                if settings.appLanguage == code {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.brewBrown)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func iconBubble(systemName: String, color: Color) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(color.opacity(0.15))
                .frame(width: 32, height: 32)
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(color)
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsStore())
}
