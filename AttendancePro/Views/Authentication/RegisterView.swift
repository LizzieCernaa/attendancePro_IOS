import SwiftUI

struct RegisterView: View {

        @EnvironmentObject private var authManager: AuthenticationManager
        @Environment(\.dismiss) private var dismiss

        @State private var nombre: String = ""
        @State private var apellido: String = ""
        @State private var email: String = ""
        @State private var telefono: String = ""
        @State private var password: String = ""
        @State private var passwordConfirm: String = ""
        @State private var alertMessage: String = ""
        @State private var showAlert: Bool = false

        var body: some View {
                Form {
                        Section("register.section.account") {
                                TextField("register.field.name", text: $nombre)
                                        .textInputAutocapitalization(.words)
                                TextField("register.field.lastname", text: $apellido)
                                        .textInputAutocapitalization(.words)
                                TextField("register.field.email", text: $email)
                                        .keyboardType(.emailAddress)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled()
                                TextField("register.field.phone", text: $telefono)
                                        .keyboardType(.phonePad)
                        }
                        Section("register.section.password") {
                                SecureField("register.field.password", text: $password)
                                SecureField("register.field.password_confirm", text: $passwordConfirm)
                                if !password.isEmpty {
                                        Text("register.password_hint")
                                                .font(.caption).foregroundColor(.secondary)
                                }
                        }
                        Section {
                                Button(action: performRegister) {
                                        Text("register.cta")
                                                .font(.headline)
                                                .frame(maxWidth: .infinity)
                                }
                                .disabled(!canSubmit)
                        }
                }
                .navigationTitle("register.title")
                .navigationBarTitleDisplayMode(.inline)
                .alert("register.alert_title", isPresented: $showAlert) {
                        Button("common.ok", role: .cancel) { }
                } message: {
                        Text(alertMessage)
                }
        }

        private var canSubmit: Bool {
                !nombre.isBlank
                        && !apellido.isBlank
                        && !email.isBlank
                        && password.count >= 6
                        && password == passwordConfirm
        }

        private func performRegister() {
                let result = authManager.register(
                        nombre: nombre,
                        apellido: apellido,
                        email: email,
                        password: password,
                        telefono: telefono.isBlank ? nil : telefono
                )
                if case .failure(let err) = result {
                        alertMessage = err.localizedDescription
                        showAlert = true
                }
                // Success: AuthenticationManager flips isAuthenticated; AttendanceProApp re-routes.
        }
}
