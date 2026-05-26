import Foundation
import CoreData

/**
 * CLASE: CoreDataManager
 *
 * DESCRIPCIÓN: Singleton para gestionar todas las operaciones de Core Data
 *              en AttendancePro. Inicializa el contenedor persistente, expone
 *              contextos para UI y background, y centraliza los CRUD sobre
 *              las 4 entidades (Docente, Grupo, Estudiante, RegistroAsistencia).
 *
 * ENTRADAS: Ninguna (singleton)
 *
 * SALIDAS: Acceso compartido a `context` y operaciones persistentes.
 *
 * RETORNO: N/A
 *
 * VARIABLES LOCALES:
 *    - persistentContainer: NSPersistentContainer - Contenedor SQLite
 *
 * FECHA: 23 Mayo 2026
 *
 * AUTOR: Equipo AttendancePro
 *
 * RUTINAS LLAMADAS:
 *    - NSPersistentContainer.loadPersistentStores
 *    - NSManagedObjectContext.save
 */
public final class CoreDataManager {

        public static let shared = CoreDataManager()

        public let persistentContainer: NSPersistentContainer

        public var context: NSManagedObjectContext {
                return persistentContainer.viewContext
        }

        private init(inMemory: Bool = false) {
                persistentContainer = Self.makeContainer(inMemory: inMemory)
                persistentContainer.viewContext.automaticallyMergesChangesFromParent = true
                persistentContainer.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        }

        public static func inMemoryInstance() -> CoreDataManager {
                return CoreDataManager(inMemory: true)
        }

        private static func makeContainer(inMemory: Bool) -> NSPersistentContainer {
                let container = NSPersistentContainer(name: "AttendancePro")
                if inMemory {
                        let desc = NSPersistentStoreDescription()
                        desc.type = NSInMemoryStoreType
                        container.persistentStoreDescriptions = [desc]
                } else {
                        for desc in container.persistentStoreDescriptions {
                                desc.shouldMigrateStoreAutomatically = true
                                desc.shouldInferMappingModelAutomatically = true
                        }
                }
                container.loadPersistentStores { _, error in
                        if let error = error as NSError? {
                                assertionFailure("Core Data load error: \(error), \(error.userInfo)")
                        }
                }
                return container
        }

        public func newBackgroundContext() -> NSManagedObjectContext {
                return persistentContainer.newBackgroundContext()
        }

        @discardableResult
        public func saveContext() -> Result<Void, AttendanceError> {
                guard context.hasChanges else { return .success(()) }
                do {
                        try context.save()
                        return .success(())
                } catch {
                        let nserror = error as NSError
                        return .failure(.persistenceFailed(nserror.localizedDescription))
                }
        }

        public func delete(_ object: NSManagedObject) -> Result<Void, AttendanceError> {
                context.delete(object)
                return saveContext()
        }

        public func fetchGrupos(docente: Docente? = nil, activos: Bool? = nil) -> [Grupo] {
                let request: NSFetchRequest<Grupo> = Grupo.fetchRequest()
                var predicates: [NSPredicate] = []
                if let docente = docente {
                        predicates.append(NSPredicate(format: "docente == %@", docente))
                }
                if let activos = activos {
                        predicates.append(NSPredicate(format: "activo == %@", NSNumber(value: activos)))
                }
                if !predicates.isEmpty {
                        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
                }
                request.sortDescriptors = [NSSortDescriptor(key: "nombre", ascending: true)]
                return (try? context.fetch(request)) ?? []
        }

        public func fetchDocente(byEmail email: String) -> Docente? {
                let request: NSFetchRequest<Docente> = Docente.fetchRequest()
                request.predicate = NSPredicate(format: "email ==[c] %@", email)
                request.fetchLimit = 1
                return (try? context.fetch(request))?.first
        }

        public func fetchDocente(byId id: UUID) -> Docente? {
                let request: NSFetchRequest<Docente> = Docente.fetchRequest()
                request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
                request.fetchLimit = 1
                return (try? context.fetch(request))?.first
        }

        public func fetchEstudiantes(en grupo: Grupo) -> [Estudiante] {
                let request: NSFetchRequest<Estudiante> = Estudiante.fetchRequest()
                request.predicate = NSPredicate(format: "grupo == %@", grupo)
                request.sortDescriptors = [
                        NSSortDescriptor(key: "apellido", ascending: true),
                        NSSortDescriptor(key: "nombre", ascending: true)
                ]
                return (try? context.fetch(request)) ?? []
        }

        public func fetchRegistros(grupo: Grupo, fecha: Date) -> [RegistroAsistencia] {
                let calendar = Calendar.current
                let inicio = calendar.startOfDay(for: fecha)
                guard let fin = calendar.date(byAdding: .day, value: 1, to: inicio) else { return [] }

                let request: NSFetchRequest<RegistroAsistencia> = RegistroAsistencia.fetchRequest()
                request.predicate = NSPredicate(
                        format: "grupo == %@ AND fecha >= %@ AND fecha < %@",
                        grupo, inicio as NSDate, fin as NSDate
                )
                return (try? context.fetch(request)) ?? []
        }

        public func fetchRegistros(grupo: Grupo, desde: Date, hasta: Date) -> [RegistroAsistencia] {
                let request: NSFetchRequest<RegistroAsistencia> = RegistroAsistencia.fetchRequest()
                request.predicate = NSPredicate(
                        format: "grupo == %@ AND fecha >= %@ AND fecha <= %@",
                        grupo, desde as NSDate, hasta as NSDate
                )
                request.sortDescriptors = [NSSortDescriptor(key: "fecha", ascending: true)]
                return (try? context.fetch(request)) ?? []
        }

        public func attendanceExists(grupo: Grupo, fecha: Date) -> Bool {
                return !fetchRegistros(grupo: grupo, fecha: fecha).isEmpty
        }

        public func currentDocente() -> Docente? {
                let request: NSFetchRequest<Docente> = Docente.fetchRequest()
                request.fetchLimit = 1
                return (try? context.fetch(request))?.first
        }

        @discardableResult
        public func ensureDocenteExists(nombre: String = "Docente", apellido: String = "Demo", email: String = "demo@unicaes.edu.sv") -> Docente {
                if let existing = currentDocente() { return existing }
                let docente = Docente(context: context)
                docente.nombre = nombre
                docente.apellido = apellido
                docente.email = email
                saveContext()
                return docente
        }
}
