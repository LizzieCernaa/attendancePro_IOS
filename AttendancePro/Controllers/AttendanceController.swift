import Foundation
import CoreData
import Combine

/**
 * CLASE: AttendanceController
 *
 * DESCRIPCIÓN: Controlador (capa MVC) que orquesta la toma de asistencia.
 *              Carga estudiantes del grupo seleccionado, mantiene el
 *              diccionario de estados por estudiante y persiste el
 *              batch de registros en Core Data tras validar la fecha.
 *
 * ENTRADAS:
 *    - grupo: Grupo seleccionado por la vista.
 *    - fecha: Date a registrar.
 *    - registros: [UUID: AttendanceStatus] por estudiante.
 *
 * SALIDAS: Result<Int, AttendanceError> con cantidad de registros guardados.
 *
 * RETORNO: Vía publicadores @Published para SwiftUI.
 *
 * VARIABLES LOCALES:
 *    - students: [Estudiante] publicado a la vista
 *    - attendanceRecords: [UUID: AttendanceStatus] estado por estudiante
 *
 * FECHA: 23 Mayo 2026
 *
 * AUTOR: Equipo AttendancePro
 *
 * RUTINAS LLAMADAS:
 *    - CoreDataManager.shared.fetchEstudiantes(en:)
 *    - ValidationManager.shared.validateAttendanceDate(grupo:fecha:)
 *    - CoreDataManager.shared.saveContext()
 */
public final class AttendanceController: ObservableObject {

        @Published public var students: [Estudiante] = []
        @Published public var attendanceRecords: [UUID: AttendanceStatus] = [:]
        @Published public var notes: [UUID: String] = [:]
        @Published public var currentGroup: Grupo?

        public init() { }

        public func load(group: Grupo) {
                currentGroup = group
                students = CoreDataManager.shared.fetchEstudiantes(en: group).filter { $0.activo }
                attendanceRecords = Dictionary(uniqueKeysWithValues: students.map { ($0.id, .presente) })
                notes = [:]
        }

        public func updateStatus(for studentId: UUID, to status: AttendanceStatus) {
                attendanceRecords[studentId] = status
        }

        public func setNote(for studentId: UUID, note: String) {
                notes[studentId] = note
        }

        public func markAllPresent() {
                for student in students {
                        attendanceRecords[student.id] = .presente
                }
        }

        public func markAllAbsent() {
                for student in students {
                        attendanceRecords[student.id] = .ausente
                }
        }

        public func saveAttendance(for grupo: Grupo, on fecha: Date, overwrite: Bool = false) -> Result<Int, AttendanceError> {
                if students.isEmpty {
                        return .failure(.noStudents)
                }

                let validation = ValidationManager.shared.validateAttendanceDate(grupo: grupo, fecha: fecha, allowOverwrite: overwrite)
                if case .failure(let err) = validation {
                        return .failure(err)
                }

                let context = CoreDataManager.shared.context

                if overwrite {
                        let existing = CoreDataManager.shared.fetchRegistros(grupo: grupo, fecha: fecha)
                        for r in existing { context.delete(r) }
                }

                var savedCount = 0
                for student in students {
                        let status = attendanceRecords[student.id] ?? .ausente
                        let record = RegistroAsistencia(context: context)
                        record.fecha = fecha.startOfDay
                        record.estado = status.rawValue
                        record.notas = notes[student.id]
                        record.estudiante = student
                        record.grupo = grupo
                        savedCount += 1
                }

                let save = CoreDataManager.shared.saveContext()
                if case .failure(let err) = save {
                        return .failure(err)
                }
                return .success(savedCount)
        }
}
