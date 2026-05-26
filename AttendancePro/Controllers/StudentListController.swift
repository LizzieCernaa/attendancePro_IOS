import Foundation
import CoreData
import UIKit

/**
 * CLASE: StudentListController
 *
 * DESCRIPCIÓN: Gestiona alta, baja, edición y búsqueda de estudiantes
 *              dentro de un grupo. Valida códigos únicos y persiste fotos
 *              via ImageManager.
 *
 * ENTRADAS:
 *    - grupo: Grupo asociado.
 *    - Datos de estudiante desde el formulario.
 *
 * SALIDAS: Lista filtrada publicada y Result<…> en operaciones.
 *
 * RETORNO: Result<Estudiante, AttendanceError> al crear, etc.
 *
 * VARIABLES LOCALES:
 *    - students: [Estudiante] publicado
 *    - searchText: String para filtrar
 *
 * FECHA: 23 Mayo 2026
 *
 * AUTOR: Equipo AttendancePro
 *
 * RUTINAS LLAMADAS:
 *    - CoreDataManager.shared.fetchEstudiantes(en:)
 *    - ValidationManager.shared.validateName / validateCodigo
 *    - ImageManager.shared.savePhoto / deletePhoto
 */
public final class StudentListController: ObservableObject {

        @Published public var students: [Estudiante] = []
        @Published public var searchText: String = ""

        public private(set) var grupo: Grupo?

        public init() { }

        public func bind(to grupo: Grupo) {
                self.grupo = grupo
                reload()
        }

        public func reload() {
                guard let grupo = grupo else { return }
                students = CoreDataManager.shared.fetchEstudiantes(en: grupo)
        }

        public var filteredStudents: [Estudiante] {
                guard !searchText.trimmed.isEmpty else { return students }
                let q = searchText.lowercased()
                return students.filter {
                        $0.nombre.lowercased().contains(q)
                                || $0.apellido.lowercased().contains(q)
                                || $0.codigo.lowercased().contains(q)
                }
        }

        public func createStudent(nombre: String, apellido: String, codigo: String, email: String?, photo: UIImage?) -> Result<Estudiante, AttendanceError> {
                guard let grupo = grupo else { return .failure(.invalidGroup) }

                if case .failure(let err) = ValidationManager.shared.validateName(nombre) { return .failure(err) }
                if case .failure(let err) = ValidationManager.shared.validateName(apellido) { return .failure(err) }
                if case .failure(let err) = ValidationManager.shared.validateCodigo(codigo, en: grupo) { return .failure(err) }
                if let email = email, case .failure(let err) = ValidationManager.shared.validateEmail(email, allowEmpty: true) {
                        return .failure(err)
                }

                let context = CoreDataManager.shared.context
                let est = Estudiante(context: context)
                est.nombre = nombre.trimmed
                est.apellido = apellido.trimmed
                est.codigo = codigo.trimmed
                est.email = email?.trimmed
                est.grupo = grupo

                if let photo = photo {
                        est.fotoPath = ImageManager.shared.savePhoto(photo, for: est.id)
                }

                if case .failure(let err) = CoreDataManager.shared.saveContext() {
                        return .failure(err)
                }
                reload()
                return .success(est)
        }

        public func deactivate(_ estudiante: Estudiante) -> Result<Void, AttendanceError> {
                estudiante.activo = false
                let result = CoreDataManager.shared.saveContext()
                reload()
                return result
        }

        public func delete(_ estudiante: Estudiante) -> Result<Void, AttendanceError> {
                ImageManager.shared.deletePhoto(relativePath: estudiante.fotoPath)
                let result = CoreDataManager.shared.delete(estudiante)
                reload()
                return result
        }
}
