import Foundation
import CoreData

/**
 * CLASE: ValidationManager
 *
 * DESCRIPCIÓN: Centraliza las reglas de validación de datos antes de
 *              persistir en Core Data: nombres, códigos únicos por grupo,
 *              emails y rangos de fechas para reportes.
 *
 * ENTRADAS: Valores ingresados por el usuario en formularios.
 *
 * SALIDAS: Result<Void, AttendanceError> con detalle de error si falla.
 *
 * RETORNO: N/A
 *
 * VARIABLES LOCALES: Ninguna (singleton sin estado mutable).
 *
 * FECHA: 23 Mayo 2026
 *
 * AUTOR: Equipo AttendancePro
 *
 * RUTINAS LLAMADAS:
 *    - CoreDataManager.shared.fetchEstudiantes(en:)
 *    - CoreDataManager.shared.attendanceExists(grupo:fecha:)
 */
public final class ValidationManager {

        public static let shared = ValidationManager()
        private init() { }

        public func validateName(_ name: String) -> Result<Void, AttendanceError> {
                let trimmed = name.trimmed
                if trimmed.count < AppConstants.MIN_NAME_LENGTH {
                        return .failure(.validationFailed("Nombre demasiado corto"))
                }
                if trimmed.count > AppConstants.MAX_NAME_LENGTH {
                        return .failure(.validationFailed("Nombre demasiado largo"))
                }
                return .success(())
        }

        public func validateEmail(_ email: String, allowEmpty: Bool = false) -> Result<Void, AttendanceError> {
                let trimmed = email.trimmed
                if trimmed.isEmpty {
                        return allowEmpty ? .success(()) : .failure(.validationFailed("Email requerido"))
                }
                return trimmed.isValidEmail
                        ? .success(())
                        : .failure(.validationFailed("Formato de email inválido"))
        }

        public func validateCodigo(_ codigo: String, en grupo: Grupo, ignoringId: UUID? = nil) -> Result<Void, AttendanceError> {
                let trimmed = codigo.trimmed
                if trimmed.count < AppConstants.MIN_CODE_LENGTH {
                        return .failure(.validationFailed("Código demasiado corto"))
                }
                if trimmed.count > AppConstants.MAX_CODE_LENGTH {
                        return .failure(.validationFailed("Código demasiado largo"))
                }
                let existentes = CoreDataManager.shared.fetchEstudiantes(en: grupo)
                let duplicado = existentes.contains { est in
                        est.codigo.lowercased() == trimmed.lowercased() && est.id != ignoringId
                }
                if duplicado {
                        return .failure(.validationFailed("Ya existe un estudiante con ese código"))
                }
                return .success(())
        }

        public func validateAttendanceDate(grupo: Grupo, fecha: Date, allowOverwrite: Bool = false) -> Result<Void, AttendanceError> {
                if !allowOverwrite, CoreDataManager.shared.attendanceExists(grupo: grupo, fecha: fecha) {
                        return .failure(.duplicateAttendance)
                }
                return .success(())
        }

        public func validateDateRange(desde: Date, hasta: Date) -> Result<Void, AttendanceError> {
                if desde > hasta {
                        return .failure(.validationFailed("La fecha inicial es posterior a la final"))
                }
                return .success(())
        }
}
