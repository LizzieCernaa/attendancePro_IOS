import Foundation
import CoreData
import CryptoKit

/**
 * CLASE: AuthenticationManager
 *
 * DESCRIPCIÓN: Centraliza el login multi-docente de AttendancePro.
 *              Hashea contraseñas con SHA256, valida credenciales contra
 *              Core Data, mantiene la sesión activa entre lanzamientos
 *              (UserDefaults) y publica el docente actual a las vistas.
 *
 * ENTRADAS:
 *    - login(email:password:) credenciales del usuario.
 *    - register(...) datos para alta de un nuevo docente.
 *
 * SALIDAS: Estado @Published (isAuthenticated, currentDocente) consumido
 *          por SwiftUI para enrutar entre LoginView y RootView.
 *
 * RETORNO: Result<Docente, AttendanceError> en login/register.
 *
 * VARIABLES LOCALES:
 *    - currentDocente: Docente? publicado
 *    - isAuthenticated: Bool publicado
 *
 * FECHA: 23 Mayo 2026
 *
 * AUTOR: Equipo AttendancePro
 *
 * RUTINAS LLAMADAS:
 *    - CoreDataManager.shared.fetchDocente(byEmail:)
 *    - ValidationManager.shared.validateName / validateEmail
 *    - CryptoKit.SHA256.hash(data:)
 */
public final class AuthenticationManager: ObservableObject {

        public static let shared = AuthenticationManager()

        @Published public private(set) var currentDocente: Docente?
        @Published public private(set) var isAuthenticated: Bool = false

        private let SESSION_USER_ID_KEY = "session_docente_id"
        private let MIN_PASSWORD_LENGTH = 6

        private init() {
                restoreSession()
        }

        public func login(email: String, password: String) -> Result<Docente, AttendanceError> {
                let trimmedEmail = email.trimmed
                if trimmedEmail.isEmpty {
                        return .failure(.validationFailed("Ingresa tu correo"))
                }
                if password.isEmpty {
                        return .failure(.validationFailed("Ingresa tu contraseña"))
                }
                guard let docente = CoreDataManager.shared.fetchDocente(byEmail: trimmedEmail) else {
                        return .failure(.validationFailed("Usuario no encontrado"))
                }
                guard let stored = docente.passwordHash, !stored.isEmpty else {
                        return .failure(.validationFailed("Esta cuenta no tiene contraseña configurada"))
                }
                guard stored == hashPassword(password) else {
                        return .failure(.validationFailed("Contraseña incorrecta"))
                }
                activate(docente: docente)
                return .success(docente)
        }

        public func register(nombre: String, apellido: String, email: String, password: String, telefono: String? = nil) -> Result<Docente, AttendanceError> {
                if case .failure(let err) = ValidationManager.shared.validateName(nombre) { return .failure(err) }
                if case .failure(let err) = ValidationManager.shared.validateName(apellido) { return .failure(err) }
                if case .failure(let err) = ValidationManager.shared.validateEmail(email) { return .failure(err) }
                if password.count < MIN_PASSWORD_LENGTH {
                        return .failure(.validationFailed("La contraseña debe tener al menos \(MIN_PASSWORD_LENGTH) caracteres"))
                }

                let normalizedEmail = email.trimmed.lowercased()
                if CoreDataManager.shared.fetchDocente(byEmail: normalizedEmail) != nil {
                        return .failure(.validationFailed("El correo ya está registrado"))
                }

                let context = CoreDataManager.shared.context
                let docente = Docente(context: context)
                docente.nombre = nombre.trimmed
                docente.apellido = apellido.trimmed
                docente.email = normalizedEmail
                docente.telefono = telefono?.trimmed
                docente.passwordHash = hashPassword(password)

                if case .failure(let err) = CoreDataManager.shared.saveContext() {
                        return .failure(err)
                }
                activate(docente: docente)
                return .success(docente)
        }

        public func logout() {
                currentDocente = nil
                isAuthenticated = false
                UserDefaults.standard.removeObject(forKey: SESSION_USER_ID_KEY)
        }

        public func hashPassword(_ password: String) -> String {
                let data = Data(password.utf8)
                let digest = SHA256.hash(data: data)
                return digest.map { String(format: "%02x", $0) }.joined()
        }

        public func updateCurrentDocenteData(nombre: String, apellido: String, telefono: String?) -> Result<Void, AttendanceError> {
                guard let docente = currentDocente else {
                        return .failure(.validationFailed("No hay sesión activa"))
                }
                if case .failure(let err) = ValidationManager.shared.validateName(nombre) { return .failure(err) }
                if case .failure(let err) = ValidationManager.shared.validateName(apellido) { return .failure(err) }
                docente.nombre = nombre.trimmed
                docente.apellido = apellido.trimmed
                docente.telefono = telefono?.trimmed
                let result = CoreDataManager.shared.saveContext()
                if case .success = result {
                        objectWillChange.send()
                }
                return result
        }

        private func activate(docente: Docente) {
                currentDocente = docente
                isAuthenticated = true
                UserDefaults.standard.set(docente.id.uuidString, forKey: SESSION_USER_ID_KEY)
        }

        private func restoreSession() {
                guard let idString = UserDefaults.standard.string(forKey: SESSION_USER_ID_KEY),
                      let id = UUID(uuidString: idString),
                      let docente = CoreDataManager.shared.fetchDocente(byId: id) else {
                        return
                }
                currentDocente = docente
                isAuthenticated = true
        }
}
