import Foundation
import CoreData

/**
 * CLASE: GroupListController
 *
 * DESCRIPCIÓN: Controla la lista de grupos del docente autenticado.
 *              Filtra siempre por AuthenticationManager.currentDocente para
 *              que ningún docente vea grupos ajenos. Gestiona alta, baja,
 *              edición y búsqueda.
 *
 * ENTRADAS: Operaciones CRUD desde la vista.
 *
 * SALIDAS: Array de grupos publicado, filtrado por docente actual.
 *
 * RETORNO: Result<Void, AttendanceError> en operaciones mutables.
 *
 * VARIABLES LOCALES:
 *    - grupos: [Grupo] publicado
 *    - searchText: String para filtrar
 *
 * FECHA: 23 Mayo 2026
 *
 * AUTOR: Equipo AttendancePro
 *
 * RUTINAS LLAMADAS:
 *    - CoreDataManager.shared.fetchGrupos(docente:activos:)
 *    - ValidationManager.shared.validateName(_:)
 *    - AuthenticationManager.shared.currentDocente
 */
public final class GroupListController: ObservableObject {

        @Published public var grupos: [Grupo] = []
        @Published public var searchText: String = ""

        public init() { }

        public func reload() {
                let docente = AuthenticationManager.shared.currentDocente
                grupos = CoreDataManager.shared.fetchGrupos(docente: docente, activos: true)
        }

        public var filteredGrupos: [Grupo] {
                guard !searchText.trimmed.isEmpty else { return grupos }
                let q = searchText.lowercased()
                return grupos.filter {
                        $0.nombre.lowercased().contains(q) || $0.materia.lowercased().contains(q)
                }
        }

        public func createGrupo(nombre: String, materia: String, horario: String?, descripcion: String?) -> Result<Grupo, AttendanceError> {
                guard let docente = AuthenticationManager.shared.currentDocente else {
                        return .failure(.validationFailed("No hay sesión activa"))
                }
                if case .failure(let err) = ValidationManager.shared.validateName(nombre) {
                        return .failure(err)
                }
                if case .failure(let err) = ValidationManager.shared.validateName(materia) {
                        return .failure(err)
                }
                let context = CoreDataManager.shared.context
                let grupo = Grupo(context: context)
                grupo.nombre = nombre.trimmed
                grupo.materia = materia.trimmed
                grupo.horario = horario?.trimmed
                grupo.descripcion = descripcion?.trimmed
                grupo.docente = docente

                if case .failure(let err) = CoreDataManager.shared.saveContext() {
                        return .failure(err)
                }
                reload()
                return .success(grupo)
        }

        public func archiveGrupo(_ grupo: Grupo) -> Result<Void, AttendanceError> {
                grupo.activo = false
                let result = CoreDataManager.shared.saveContext()
                reload()
                return result
        }

        public func deleteGrupo(_ grupo: Grupo) -> Result<Void, AttendanceError> {
                let result = CoreDataManager.shared.delete(grupo)
                reload()
                return result
        }
}
