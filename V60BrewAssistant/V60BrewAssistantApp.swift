import SwiftUI

@main
struct V60BrewAssistantApp: App {

    @StateObject private var brewViewModel = BrewViewModel()
    @StateObject private var historyStore  = HistoryStore()
    @StateObject private var profileStore  = ProfileStore()
    @StateObject private var beanStore     = BeanStore()
    @StateObject private var settings      = SettingsStore()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(brewViewModel)
                .environmentObject(historyStore)
                .environmentObject(profileStore)
                .environmentObject(beanStore)
                .environmentObject(settings)
                // Apply user's chosen color scheme (light by default)
                .preferredColorScheme(settings.preferredColorScheme)
                // Apply RTL layout for Arabic
                .environment(\.layoutDirection, settings.layoutDirection)
        }
    }
}
