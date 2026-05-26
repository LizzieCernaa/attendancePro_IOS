import SwiftUI

@main
struct AttendanceProApp: App {

        @StateObject private var localeManager = LocaleManager.shared
        @StateObject private var authManager = AuthenticationManager.shared

        init() {
                DemoDataManager.shared.createDemoDataIfNeeded()
        }

        var body: some Scene {
                WindowGroup {
                        Group {
                                if authManager.isAuthenticated {
                                        RootView()
                                } else {
                                        LoginView()
                                }
                        }
                        .environmentObject(localeManager)
                        .environmentObject(authManager)
                        .environment(\.locale, localeManager.currentLocale)
                        .environment(\.managedObjectContext, CoreDataManager.shared.context)
                }
        }
}

struct RootView: View {
        var body: some View {
                TabView {
                        HomeView()
                                .tabItem {
                                        Label("home.tab", systemImage: "house.fill")
                                }

                        GroupListView()
                                .tabItem {
                                        Label("groups.tab", systemImage: "person.3.fill")
                                }

                        ReportsView()
                                .tabItem {
                                        Label("reports.tab", systemImage: "doc.text.fill")
                                }

                        SettingsView()
                                .tabItem {
                                        Label("settings.tab", systemImage: "gearshape.fill")
                                }
                }
        }
}
