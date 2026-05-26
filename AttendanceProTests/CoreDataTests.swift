import XCTest
import CoreData
@testable import AttendancePro

final class CoreDataTests: XCTestCase {

        var manager: CoreDataManager!
        var context: NSManagedObjectContext { manager.context }

        override func setUp() {
                super.setUp()
                manager = CoreDataManager.inMemoryInstance()
        }

        override func tearDown() {
                manager = nil
                super.tearDown()
        }

        func test_grupo_creation_assigns_uuid_and_date() {
                let grupo = Grupo(context: context)
                grupo.nombre = "Test"
                grupo.materia = "Math"
                XCTAssertNotEqual(grupo.id, UUID(uuid: UUID_NULL))
                XCTAssertTrue(grupo.activo)
                XCTAssertTrue(Date().timeIntervalSince(grupo.fechaCreacion) < 2)
        }

        func test_estudiante_creation_links_to_grupo() {
                let grupo = makeGrupo()
                let est = Estudiante(context: context)
                est.nombre = "Ana"
                est.apellido = "García"
                est.codigo = "A001"
                est.grupo = grupo

                XCTAssertEqual(grupo.estudiantesArray.count, 1)
                XCTAssertEqual(grupo.estudiantesArray.first?.nombreCompleto, "Ana García")
        }

        func test_cascade_delete_grupo_removes_estudiantes() throws {
                let grupo = makeGrupo()
                let est = Estudiante(context: context)
                est.nombre = "Luis"; est.apellido = "Pérez"; est.codigo = "L001"; est.grupo = grupo
                try context.save()

                context.delete(grupo)
                try context.save()

                let request: NSFetchRequest<Estudiante> = Estudiante.fetchRequest()
                let remaining = try context.fetch(request)
                XCTAssertEqual(remaining.count, 0)
        }

        func test_registro_attendance_status_round_trip() {
                let grupo = makeGrupo()
                let registro = RegistroAsistencia(context: context)
                registro.fecha = Date()
                registro.estado = AttendanceStatus.tardanza.rawValue
                registro.grupo = grupo

                XCTAssertEqual(registro.attendanceStatus, .tardanza)
        }

        func test_attendance_exists_detects_same_day_records() throws {
                let grupo = makeGrupo()
                let registro = RegistroAsistencia(context: context)
                registro.fecha = Date()
                registro.estado = AttendanceStatus.presente.rawValue
                registro.grupo = grupo
                try context.save()

                XCTAssertTrue(manager.attendanceExists(grupo: grupo, fecha: Date()))
                XCTAssertFalse(manager.attendanceExists(grupo: grupo, fecha: Date().adding(days: 1)))
        }

        // MARK: Helpers

        private func makeGrupo() -> Grupo {
                let grupo = Grupo(context: context)
                grupo.nombre = "Grupo \(UUID().uuidString.prefix(4))"
                grupo.materia = "Materia"
                return grupo
        }
}

private let UUID_NULL = (UInt8(0), UInt8(0), UInt8(0), UInt8(0), UInt8(0), UInt8(0), UInt8(0), UInt8(0),
                                                  UInt8(0), UInt8(0), UInt8(0), UInt8(0), UInt8(0), UInt8(0), UInt8(0), UInt8(0))
