import Foundation
import CoreData

@objc(Estudiante)
public class Estudiante: NSManagedObject {

        public override func awakeFromInsert() {
                super.awakeFromInsert()
                setPrimitiveValue(UUID(), forKey: "id")
                setPrimitiveValue(true, forKey: "activo")
        }
}

extension Estudiante {

        @nonobjc public class func fetchRequest() -> NSFetchRequest<Estudiante> {
                return NSFetchRequest<Estudiante>(entityName: "Estudiante")
        }

        @NSManaged public var id: UUID
        @NSManaged public var nombre: String
        @NSManaged public var apellido: String
        @NSManaged public var codigo: String
        @NSManaged public var email: String?
        @NSManaged public var fotoPath: String?
        @NSManaged public var activo: Bool
        @NSManaged public var grupo: Grupo?
        @NSManaged public var registros: NSSet?

        public var nombreCompleto: String {
                return "\(nombre) \(apellido)"
        }

        public var iniciales: String {
                let primeraN = nombre.first.map(String.init) ?? ""
                let primeraA = apellido.first.map(String.init) ?? ""
                return (primeraN + primeraA).uppercased()
        }

        public var registrosArray: [RegistroAsistencia] {
                let set = registros as? Set<RegistroAsistencia> ?? []
                return set.sorted { $0.fecha > $1.fecha }
        }
}

extension Estudiante {

        @objc(addRegistrosObject:)
        @NSManaged public func addToRegistros(_ value: RegistroAsistencia)

        @objc(removeRegistrosObject:)
        @NSManaged public func removeFromRegistros(_ value: RegistroAsistencia)

        @objc(addRegistros:)
        @NSManaged public func addToRegistros(_ values: NSSet)

        @objc(removeRegistros:)
        @NSManaged public func removeFromRegistros(_ values: NSSet)
}

extension Estudiante: Identifiable { }
