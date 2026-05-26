import Foundation
import CoreData

@objc(RegistroAsistencia)
public class RegistroAsistencia: NSManagedObject {

        public override func awakeFromInsert() {
                super.awakeFromInsert()
                setPrimitiveValue(UUID(), forKey: "id")
                setPrimitiveValue(Date(), forKey: "horaRegistro")
        }
}

extension RegistroAsistencia {

        @nonobjc public class func fetchRequest() -> NSFetchRequest<RegistroAsistencia> {
                return NSFetchRequest<RegistroAsistencia>(entityName: "RegistroAsistencia")
        }

        @NSManaged public var id: UUID
        @NSManaged public var fecha: Date
        @NSManaged public var estado: String
        @NSManaged public var notas: String?
        @NSManaged public var horaRegistro: Date
        @NSManaged public var estudiante: Estudiante?
        @NSManaged public var grupo: Grupo?

        public var attendanceStatus: AttendanceStatus {
                return AttendanceStatus(rawValue: estado) ?? .ausente
        }
}

extension RegistroAsistencia: Identifiable { }
