import SwiftUI

struct SettingsView: View {

        @EnvironmentObject private var localeManager: LocaleManager
        @AppStorage(AppConstants.UserDefaultsKey.FACE_ID_ENABLED) private var faceIdEnabled: Bool = false

        var body: some View {
                NavigationView {
                        Form {
                                Section("settings.section.profile") {
                                        NavigationLink(destination: ProfileView()) {
                                                Label("settings.profile", systemImage: "person.crop.circle")
                                        }
                                }

                                Section("settings.section.language") {
                                        Picker("settings.language", selection: Binding(
                                                get: { localeManager.currentLanguage },
                                                set: { localeManager.setLanguage($0) }
                                        )) {
                                                Text("Español").tag("es")
                                                Text("English").tag("en")
                                                Text("Português").tag("pt")
                                        }
                                        .pickerStyle(.segmented)
                                }

                                Section("settings.section.security") {
                                        Toggle("settings.face_id", isOn: $faceIdEnabled)
                                }

                                Section("settings.section.about") {
                                        LabeledContent("settings.about.version", value: AppConstants.APP_VERSION)
                                        LabeledContent("settings.about.bundle", value: AppConstants.BUNDLE_ID)
                                }
                        }
                        .navigationTitle("settings.title")
                }
                .navigationViewStyle(.stack)
        }
}
