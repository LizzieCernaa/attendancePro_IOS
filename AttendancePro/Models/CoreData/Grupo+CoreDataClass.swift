import Foundation
import CoreData

@objc(Grupo)
public class Grupo: NSManagedObject {

        public override func awakeFromInsert() {
                super.awakeFromInsert()
                setPrimitiveValue(UUID(), forKey: "id")
                setPrimitiveValue(Date(), forKey: "fechaCreacion")
                setPrimitiveValue(true, forKey: "activo")
        }
}

extension Grupo {

        @nonobjc public class func fetchRequest() -> NSFetchRequest<Grupo> {
                return NSFetchRequest<Grupo>(entityName: "Grupo")
        }

        @NSManaged public var id: UUID
        @NSManaged public var nombre: String
        @NSManaged public var materia: String
        @NSManaged public var horario: String?
        @NSManaged public var descripcion: String?
        @NSManaged public var activo: Bool
        @NSManaged public var fechaCreacion: Date
        @NSManaged public var docente: Docente?
        @NSManaged public var estudiantes: NSSet?
        @NSManaged public var registros: NSSet?

        public var estudiantesArray: [Estudiante] {
                let set = estudiantes as? Set<Estudiante> ?? []
                return set.sorted { $0.apellido < $1.apellido }
        }

        public var registrosArray: [RegistroAsistencia] {
                let set = registros as? Set<RegistroAsistencia> ?? []
                return set.sorted { $0.fecha > $1.fecha }
        }

        public var estudiantesActivos: [Estudiante] {
                return estudiantesArray.filter { $0.activo }
        }
}

extension Grupo {

        @objc(addEstudiantesObject:)
        @NSManaged public func addToEstudiantes(_ value: Estudiante)

        @objc(removeEstudiantesObject:)
        @NSManaged public func removeFromEstudiantes(_ value: Estudiante)

        @objc(addEstudiantes:)
        @NSManaged public func addToEstudiantes(_ values: NSSet)

        @objc(removeEstudiantes:)
        @NSManaged public func removeFromEstudiantes(_ values: NSSet)

        @objc(addRegistrosObject:)
        @NSManaged public func addToRegistros(_ value: RegistroAsistencia)

        @objc(removeRegistrosObject:)
        @NSManaged public func removeFromRegistros(_ value: RegistroAsistencia)

        @objc(addRegistros:)
        @NSManaged public func addToRegistros(_ values: NSSet)

        @objc(removeRegistros:)
        @NSManaged public func removeFromRegistros(_ values: NSSet)
}

extension Grupo: Identifiable { }
