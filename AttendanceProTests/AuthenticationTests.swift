import XCTest
import CoreData
@testable import AttendancePro

final class AuthenticationTests: XCTestCase {

        var manager: AuthenticationManager { AuthenticationManager.shared }
        var context: NSManagedObjectContext { CoreDataManager.shared.context }
        var createdDocentes: [Docente] = []
        var savedSessionId: String?

        override func setUp() {
                super.setUp()
                savedSessionId = UserDefaults.standard.string(forKey: "session_docente_id")
                manager.logout()
                createdDocentes = []
        }

        override func tearDown() {
                manager.logout()
                for d in createdDocentes { context.delete(d) }
                try? context.save()
                createdDocentes = []
                if let saved = savedSessionId {
                        UserDefaults.standard.set(saved, forKey: "session_docente_id")
                } else {
                        UserDefaults.standard.removeObject(forKey: "session_docente_id")
                }
                super.tearDown()
        }

        func test_hashPassword_is_deterministic() {
                let h1 = manager.hashPassword("hello123")
                let h2 = manager.hashPassword("hello123")
                XCTAssertEqual(h1, h2)
                XCTAssertEqual(h1.count, 64) // SHA256 hex
        }

        func test_hashPassword_differs_for_different_inputs() {
                let h1 = manager.hashPassword("password")
                let h2 = manager.hashPassword("Password")
                XCTAssertNotEqual(h1, h2)
        }

        func test_register_creates_docente_and_activates_session() {
                let email = "test.\(UUID().uuidString.prefix(6))@unicaes.edu"
                let result = manager.register(nombre: "Test", apellido: "User", email: email, password: "secret123")
                switch result {
                case .success(let d):
                        XCTAssertEqual(d.email, email.lowercased())
                        XCTAssertNotNil(d.passwordHash)
                        XCTAssertTrue(manager.isAuthenticated)
                        XCTAssertEqual(manager.currentDocente?.email, email.lowercased())
                        createdDocentes.append(d)
                case .failure(let err):
                        XCTFail("Should succeed: \(err)")
                }
        }

        func test_register_rejects_duplicate_email() {
                let email = "dup.\(UUID().uuidString.prefix(6))@unicaes.edu"
                if case .success(let d) = manager.register(nombre: "First", apellido: "User", email: email, password: "secret123") {
                        createdDocentes.append(d)
                }
                manager.logout()
                let second = manager.register(nombre: "Second", apellido: "User", email: email, password: "another123")
                if case .success = second { XCTFail("Duplicate should fail") }
        }

        func test_register_rejects_short_password() {
                let result = manager.register(nombre: "Short", apellido: "Pass", email: "short.\(UUID().uuidString.prefix(4))@unicaes.edu", password: "abc")
                if case .success = result { XCTFail("Should reject short password") }
        }

        func test_login_succeeds_with_correct_credentials() {
                let email = "login.\(UUID().uuidString.prefix(6))@unicaes.edu"
                if case .success(let d) = manager.register(nombre: "Login", apellido: "Test", email: email, password: "rightpass") {
                        createdDocentes.append(d)
                }
                manager.logout()
                let result = manager.login(email: email, password: "rightpass")
                switch result {
                case .success: XCTAssertTrue(manager.isAuthenticated)
                case .failure(let err): XCTFail("Should succeed: \(err)")
                }
        }

        func test_login_fails_with_wrong_password() {
                let email = "wrong.\(UUID().uuidString.prefix(6))@unicaes.edu"
                if case .success(let d) = manager.register(nombre: "Wrong", apellido: "Pwd", email: email, password: "rightpass") {
                        createdDocentes.append(d)
                }
                manager.logout()
                let result = manager.login(email: email, password: "WRONG")
                if case .success = result { XCTFail("Should reject wrong password") }
                XCTAssertFalse(manager.isAuthenticated)
        }

        func test_login_fails_for_unknown_user() {
                let result = manager.login(email: "ghost@nowhere.com", password: "anything")
                if case .success = result { XCTFail("Unknown user should fail") }
        }

        func test_logout_clears_session() {
                let email = "logout.\(UUID().uuidString.prefix(6))@unicaes.edu"
                if case .success(let d) = manager.register(nombre: "Log", apellido: "Out", email: email, password: "secret123") {
                        createdDocentes.append(d)
                }
                XCTAssertTrue(manager.isAuthenticated)
                manager.logout()
                XCTAssertFalse(manager.isAuthenticated)
                XCTAssertNil(manager.currentDocente)
        }
}
