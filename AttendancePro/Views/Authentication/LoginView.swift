import SwiftUI

struct LoginView: View {

        @EnvironmentObject private var authManager: AuthenticationManager
        @State private var email: String = ""
        @State private var password: String = ""
        @State private var alertMessage: String = ""
        @State private var showAlert: Bool = false
        @State private var showRegister: Bool = false

        var body: some View {
                NavigationStack {
                        ScrollView {
                                VStack(spacing: 24) {
                                        brandHeader
                                        formCard
                                        demoHint
                                        registerLink
                                }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 40)
                        }
                        .background(Color(.systemGroupedBackground).ignoresSafeArea())
                        .alert("login.alert_title", isPresented: $showAlert) {
                                Button("common.ok", role: .cancel) { }
                        } message: {
                                Text(alertMessage)
                        }
                        .navigationDestination(isPresented: $showRegister) {
                                RegisterView()
                        }
                }
        }

        private var brandHeader: some View {
                VStack(spacing: 12) {
                        ZStack {
                                Circle()
                                        .fill(LinearGradient(colors: [Color.accentColor, Color.accentColor.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 110, height: 110)
                                Image(systemName: "checkmark.seal.fill")
                                        .resizable().scaledToFit()
                                        .frame(width: 56, height: 56)
                                        .foregroundColor(.white)
                        }
                        Text("AttendancePro")
                                .font(.largeTitle).bold()
                        Text("login.tagline")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                }
                .padding(.top, 20)
        }

        private var formCard: some View {
                VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 6) {
                                Text("login.email").font(.caption).foregroundColor(.secondary)
                                TextField("login.email_placeholder", text: $email)
                                        .keyboardType(.emailAddress)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled()
                                        .padding(12)
                                        .background(Color(.secondarySystemBackground))
                                        .cornerRadius(8)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                                Text("login.password").font(.caption).foregroundColor(.secondary)
                                SecureField("login.password_placeholder", text: $password)
                                        .padding(12)
                                        .background(Color(.secondarySystemBackground))
                                        .cornerRadius(8)
                        }
                        Button(action: performLogin) {
                                Text("login.cta")
                                        .font(.headline)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(canSubmit ? Color.accentColor : Color.accentColor.opacity(0.4))
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                        }
                        .disabled(!canSubmit)
                        .padding(.top, 4)
                }
                .padding(20)
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        }

        private var demoHint: some View {
                VStack(alignment: .leading, spacing: 6) {
                        Text("login.demo_title").font(.caption).bold().foregroundColor(.secondary)
                        Text("christian@attendancepro.com")
                                .font(.caption.monospaced())
                        Text("demo123456")
                                .font(.caption.monospaced())
                        Button(action: fillDemoCredentials) {
                                Text("login.demo_fill")
                                        .font(.caption)
                        }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color.accentColor.opacity(0.08))
                .cornerRadius(8)
        }

        private var registerLink: some View {
                HStack(spacing: 4) {
                        Text("login.no_account")
                                .foregroundColor(.secondary)
                        Button("login.register_cta") { showRegister = true }
                }
                .font(.callout)
        }

        private var canSubmit: Bool {
                !email.isBlank && !password.isEmpty
        }

        private func fillDemoCredentials() {
                email = "christian@attendancepro.com"
                password = "demo123456"
        }

        private func performLogin() {
                let result = authManager.login(email: email, password: password)
                if case .failure(let err) = result {
                        alertMessage = err.localizedDescription
                        showAlert = true
                }
        }
}
