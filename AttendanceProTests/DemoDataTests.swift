import XCTest
import CoreData
@testable import AttendancePro

final class DemoDataTests: XCTestCase {

        var context: NSManagedObjectContext { CoreDataManager.shared.context }

        override func tearDown() {
                AuthenticationManager.shared.logout()
                super.tearDown()
        }

        func test_seeds_christian_when_missing() {
                purgeChristian()
                let created = DemoDataManager.shared.createDemoDataIfNeeded()
                XCTAssertTrue(created, "Should seed when Christian missing")

                let christian = CoreDataManager.shared.fetchDocente(byEmail: DemoDataManager.demoEmail)
                XCTAssertNotNil(christian)
                XCTAssertEqual(christian?.nombre, "Christian")
                XCTAssertEqual(christian?.apellido, "Fernández")
                XCTAssertNotNil(christian?.passwordHash)
        }

        func test_seeds_five_groups_and_43_students() {
                purgeChristian()
                _ = DemoDataManager.shared.createDemoDataIfNeeded()

                let christian = CoreDataManager.shared.fetchDocente(byEmail: DemoDataManager.demoEmail)
                XCTAssertNotNil(christian)
                XCTAssertEqual(christian?.gruposArray.count, 5)

                let totalStudents = christian?.gruposArray.reduce(0) { $0 + $1.estudiantesArray.count } ?? 0
                XCTAssertEqual(totalStudents, 43)
        }

        func test_seeds_attendance_records() {
                purgeChristian()
                _ = DemoDataManager.shared.createDemoDataIfNeeded()

                let christian = CoreDataManager.shared.fetchDocente(byEmail: DemoDataManager.demoEmail)
                let totalRegistros = christian?.gruposArray.reduce(0) { $0 + $1.registrosArray.count } ?? 0
                XCTAssertGreaterThan(totalRegistros, 0)
        }

        func test_is_idempotent_on_second_call() {
                purgeChristian()
                _ = DemoDataManager.shared.createDemoDataIfNeeded()
                let createdAgain = DemoDataManager.shared.createDemoDataIfNeeded()
                XCTAssertFalse(createdAgain, "Second call should be a no-op")

                let christian = CoreDataManager.shared.fetchDocente(byEmail: DemoDataManager.demoEmail)
                XCTAssertEqual(christian?.gruposArray.count, 5, "Group count must remain 5")
        }

        func test_demo_password_login_works() {
                purgeChristian()
                _ = DemoDataManager.shared.createDemoDataIfNeeded()

                let result = AuthenticationManager.shared.login(email: DemoDataManager.demoEmail, password: DemoDataManager.demoPassword)
                if case .failure(let err) = result {
                        XCTFail("Demo login should succeed: \(err)")
                }
                XCTAssertTrue(AuthenticationManager.shared.isAuthenticated)
        }

        // MARK: Helpers

        private func purgeChristian() {
                if let existing = CoreDataManager.shared.fetchDocente(byEmail: DemoDataManager.demoEmail) {
                        context.delete(existing)
                        try? context.save()
                }
        }
}
