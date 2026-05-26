import SwiftUI

struct ProfileView: View {

        @EnvironmentObject private var authManager: AuthenticationManager
        @State private var nombre: String = ""
        @State private var apellido: String = ""
        @State private var telefono: String = ""
        @State private var savedMessage: String?
        @State private var errorMessage: String?
        @State private var showLogoutConfirm = false

        var body: some View {
                Form {
                        Section {
                                avatarHeader
                                        .frame(maxWidth: .infinity)
                                        .listRowBackground(Color.clear)
                        }

                        Section("profile.section.info") {
                                TextField("profile.field.name", text: $nombre)
                                        .textInputAutocapitalization(.words)
                                TextField("profile.field.lastname", text: $apellido)
                                        .textInputAutocapitalization(.words)
                                LabeledContent("profile.field.email", value: authManager.currentDocente?.email ?? "")
                                TextField("profile.field.phone", text: $telefono)
                                        .keyboardType(.phonePad)
                        }

                        Section {
                                Button("common.save", action: save)
                                        .disabled(nombre.isBlank || apellido.isBlank)
                                if let savedMessage = savedMessage {
                                        Text(savedMessage).font(.caption).foregroundColor(.green)
                                }
                                if let errorMessage = errorMessage {
                                        Text(errorMessage).font(.caption).foregroundColor(.red)
                                }
                        }

                        Section {
                                Button(role: .destructive) {
                                        showLogoutConfirm = true
                                } label: {
                                        Label("profile.logout", systemImage: "rectangle.portrait.and.arrow.right")
                                }
                        }
                }
                .navigationTitle("profile.title")
                .onAppear(perform: load)
                .confirmationDialog(
                        Text("profile.logout_confirm"),
                        isPresented: $showLogoutConfirm,
                        titleVisibility: .visible
                ) {
                        Button("profile.logout", role: .destructive) {
                                authManager.logout()
                        }
                        Button("common.cancel", role: .cancel) { }
                }
        }

        private var avatarHeader: some View {
                VStack(spacing: 12) {
                        ZStack {
                                Circle()
                                        .fill(LinearGradient(colors: [Color.accentColor, Color.accentColor.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 96, height: 96)
                                Text(initials)
                                        .font(.system(size: 34, weight: .bold))
                                        .foregroundColor(.white)
                        }
                        Text(authManager.currentDocente?.nombreCompleto ?? "—")
                                .font(.title3).bold()
                        Text(authManager.currentDocente?.email ?? "")
                                .font(.caption).foregroundColor(.secondary)
                }
                .padding(.vertical, 12)
        }

        private var initials: String {
                authManager.currentDocente?.nombreCompleto.initials ?? "?"
        }

        private func load() {
                guard let docente = authManager.currentDocente else { return }
                nombre = docente.nombre
                apellido = docente.apellido
                telefono = docente.telefono ?? ""
        }

        private func save() {
                savedMessage = nil
                errorMessage = nil
                let result = authManager.updateCurrentDocenteData(
                        nombre: nombre,
                        apellido: apellido,
                        telefono: telefono.isBlank ? nil : telefono
                )
                switch result {
                case .success:
                        savedMessage = NSLocalizedString("profile.saved", value: "Perfil guardado", comment: "")
                case .failure(let err):
                        errorMessage = err.localizedDescription
                }
        }
}
