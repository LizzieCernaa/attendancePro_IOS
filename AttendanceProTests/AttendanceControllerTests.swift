import XCTest
import CoreData
@testable import AttendancePro

final class AttendanceControllerTests: XCTestCase {

        var controller: AttendanceController!
        var context: NSManagedObjectContext { CoreDataManager.shared.context }
        var createdObjects: [NSManagedObject] = []

        override func setUp() {
                super.setUp()
                controller = AttendanceController()
                createdObjects = []
        }

        override func tearDown() {
                for obj in createdObjects { context.delete(obj) }
                try? context.save()
                controller = nil
                createdObjects = []
                super.tearDown()
        }

        func test_load_populates_students_and_defaults_presente() {
                let grupo = makeGrupoWithStudents(count: 3)
                controller.load(group: grupo)
                XCTAssertEqual(controller.students.count, 3)
                XCTAssertTrue(controller.attendanceRecords.values.allSatisfy { $0 == .presente })
        }

        func test_markAllAbsent_sets_all_to_ausente() {
                let grupo = makeGrupoWithStudents(count: 2)
                controller.load(group: grupo)
                controller.markAllAbsent()
                XCTAssertTrue(controller.attendanceRecords.values.allSatisfy { $0 == .ausente })
        }

        func test_saveAttendance_with_no_students_returns_noStudents() {
                let grupo = makeGrupoWithStudents(count: 0)
                controller.load(group: grupo)
                let result = controller.saveAttendance(for: grupo, on: Date())
                if case .failure(.noStudents) = result { return }
                XCTFail("Expected .noStudents, got \(result)")
        }

        func test_saveAttendance_succeeds_and_persists_records() throws {
                let grupo = makeGrupoWithStudents(count: 2)
                controller.load(group: grupo)
                let result = controller.saveAttendance(for: grupo, on: Date())
                switch result {
                case .success(let count): XCTAssertEqual(count, 2)
                case .failure(let err): XCTFail("Unexpected error: \(err)")
                }

                let request: NSFetchRequest<RegistroAsistencia> = RegistroAsistencia.fetchRequest()
                request.predicate = NSPredicate(format: "grupo == %@", grupo)
                let saved = try context.fetch(request)
                XCTAssertEqual(saved.count, 2)
                createdObjects.append(contentsOf: saved)
        }

        // MARK: Helpers

        private func makeGrupoWithStudents(count: Int) -> Grupo {
                let grupo = Grupo(context: context)
                grupo.nombre = "Test \(UUID().uuidString.prefix(4))"
                grupo.materia = "Materia"
                createdObjects.append(grupo)

                for i in 0..<count {
                        let est = Estudiante(context: context)
                        est.nombre = "Nombre\(i)"
                        est.apellido = "Apellido\(i)"
                        est.codigo = "C\(UUID().uuidString.prefix(4))-\(i)"
                        est.grupo = grupo
                        createdObjects.append(est)
                }
                try? context.save()
                return grupo
        }
}
