import Foundation
import CoreData

@objc(Docente)
public class Docente: NSManagedObject {

        public override func awakeFromInsert() {
                super.awakeFromInsert()
                setPrimitiveValue(UUID(), forKey: "id")
        }
}

extension Docente {

        @nonobjc public class func fetchRequest() -> NSFetchRequest<Docente> {
                return NSFetchRequest<Docente>(entityName: "Docente")
        }

        @NSManaged public var id: UUID
        @NSManaged public var nombre: String
        @NSManaged public var apellido: String
        @NSManaged public var email: String
        @NSManaged public var telefono: String?
        @NSManaged public var fotoPath: String?
        @NSManaged public var passwordHash: String?
        @NSManaged public var grupos: NSSet?

        public var nombreCompleto: String {
                return "\(nombre) \(apellido)"
        }

        public var gruposArray: [Grupo] {
                let set = grupos as? Set<Grupo> ?? []
                return set.sorted { $0.nombre < $1.nombre }
        }
}

extension Docente {

        @objc(addGruposObject:)
        @NSManaged public func addToGrupos(_ value: Grupo)

        @objc(removeGruposObject:)
        @NSManaged public func removeFromGrupos(_ value: Grupo)

        @objc(addGrupos:)
        @NSManaged public func addToGrupos(_ values: NSSet)

        @objc(removeGrupos:)
        @NSManaged public func removeFromGrupos(_ values: NSSet)
}

extension Docente: Identifiable { }
