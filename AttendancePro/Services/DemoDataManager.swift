import Foundation
import CoreData

/**
 * CLASE: DemoDataManager
 *
 * DESCRIPCIÓN: Siembra una sola vez los datos de demostración de
 *              AttendancePro: docente "Christian Fernández", 5 grupos
 *              (Matemáticas, Programación Web, Física, Inglés B1,
 *              Historia Universal), 43 estudiantes y ~12 sesiones de
 *              asistencia con distribución realista
 *              (70% presente / 15% ausente / 10% tardanza / 5% justificado).
 *
 * ENTRADAS: Ninguna (lee CryptoKit hash via AuthenticationManager).
 *
 * SALIDAS: Datos persistidos en Core Data.
 *
 * RETORNO: Void.
 *
 * VARIABLES LOCALES:
 *    - context: NSManagedObjectContext - Contexto principal
 *
 * FECHA: 23 Mayo 2026
 *
 * AUTOR: Equipo AttendancePro
 *
 * RUTINAS LLAMADAS:
 *    - CoreDataManager.shared.fetchDocente(byEmail:)
 *    - AuthenticationManager.shared.hashPassword(_:)
 *    - CoreDataManager.shared.saveContext()
 */
public final class DemoDataManager {

        public static let shared = DemoDataManager()
        private init() { }

        public static let demoEmail = "christian@attendancepro.com"
        public static let demoPassword = "demo123456"

        @discardableResult
        public func createDemoDataIfNeeded() -> Bool {
                if CoreDataManager.shared.fetchDocente(byEmail: Self.demoEmail) != nil {
                        return false
                }
                seed()
                return true
        }

        private func seed() {
                let context = CoreDataManager.shared.context
                let christian = createChristian(in: context)
                let grupos = createGroups(for: christian, in: context)
                createAttendanceRecords(for: grupos, in: context)
                _ = CoreDataManager.shared.saveContext()
        }

        private func createChristian(in context: NSManagedObjectContext) -> Docente {
                let docente = Docente(context: context)
                docente.nombre = "Christian"
                docente.apellido = "Fernández"
                docente.email = Self.demoEmail
                docente.telefono = "+503 7777-8888"
                docente.passwordHash = AuthenticationManager.shared.hashPassword(Self.demoPassword)
                return docente
        }

        private func createGroups(for docente: Docente, in context: NSManagedObjectContext) -> [Grupo] {
                let specs: [GroupSpec] = [
                        .init(nombre: "Matemáticas Avanzadas",
                                  materia: "Matemáticas",
                                  horario: "Lunes y Miércoles 8:00 AM - 10:00 AM",
                                  descripcion: "Cálculo diferencial e integral para nivel universitario",
                                  monthsAgo: 3,
                                  students: [
                                                ("Ana María", "García", "MAT001"),
                                                ("Carlos Alberto", "Martínez", "MAT002"),
                                                ("Diana Patricia", "López", "MAT003"),
                                                ("Eduardo José", "Hernández", "MAT004"),
                                                ("Fernanda Isabel", "Rodríguez", "MAT005"),
                                                ("Gabriel Antonio", "Pérez", "MAT006"),
                                                ("Helena Victoria", "Sánchez", "MAT007"),
                                                ("Ignacio Fernando", "Torres", "MAT008")
                                  ]),
                        .init(nombre: "Programación Web",
                                  materia: "Informática",
                                  horario: "Martes y Jueves 2:00 PM - 4:00 PM",
                                  descripcion: "HTML, CSS, JavaScript y frameworks modernos",
                                  monthsAgo: 2,
                                  students: [
                                                ("Javier Alexis", "Ramírez", "WEB001"),
                                                ("Karen Sofía", "González", "WEB002"),
                                                ("Leonardo David", "Castro", "WEB003"),
                                                ("Mónica Alejandra", "Flores", "WEB004"),
                                                ("Nicolás Sebastián", "Morales", "WEB005"),
                                                ("Olivia Valentina", "Ortiz", "WEB006"),
                                                ("Pablo Andrés", "Vargas", "WEB007"),
                                                ("Quintana María", "Mendoza", "WEB008"),
                                                ("Roberto Enrique", "Ruiz", "WEB009"),
                                                ("Samantha Paola", "Jiménez", "WEB010")
                                  ]),
                        .init(nombre: "Física Experimental",
                                  materia: "Física",
                                  horario: "Viernes 9:00 AM - 12:00 PM",
                                  descripcion: "Laboratorio de mecánica clásica y termodinámica",
                                  monthsAgo: 2,
                                  students: [
                                                ("Tomás Emilio", "Cruz", "FIS001"),
                                                ("Úrsula Daniela", "Reyes", "FIS002"),
                                                ("Vicente Manuel", "Herrera", "FIS003"),
                                                ("Ximena Carolina", "Navarro", "FIS004"),
                                                ("Yolanda Beatriz", "Medina", "FIS005"),
                                                ("Zacarías Rodrigo", "Campos", "FIS006")
                                  ]),
                        .init(nombre: "Inglés Intermedio B1",
                                  materia: "Idiomas",
                                  horario: "Lunes, Miércoles y Viernes 10:00 AM - 11:30 AM",
                                  descripcion: "Desarrollo de habilidades comunicativas en inglés nivel B1",
                                  monthsAgo: 1,
                                  students: [
                                                ("Adriana Elizabeth", "Romero", "ENG001"),
                                                ("Benjamín Santiago", "Aguilar", "ENG002"),
                                                ("Camila Andrea", "Guzmán", "ENG003"),
                                                ("Daniel Francisco", "Vega", "ENG004"),
                                                ("Estefanía Lucía", "Delgado", "ENG005"),
                                                ("Felipe Arturo", "Molina", "ENG006"),
                                                ("Gabriela Monserrat", "Castillo", "ENG007"),
                                                ("Hugo Alejandro", "Ríos", "ENG008"),
                                                ("Irene Patricia", "Domínguez", "ENG009"),
                                                ("Jorge Luis", "Guerrero", "ENG010"),
                                                ("Laura Fernanda", "Silva", "ENG011"),
                                                ("Mateo Rafael", "Peña", "ENG012")
                                  ]),
                        .init(nombre: "Historia Universal",
                                  materia: "Ciencias Sociales",
                                  horario: "Martes y Jueves 8:00 AM - 10:00 AM",
                                  descripcion: "Desde las civilizaciones antiguas hasta la era contemporánea",
                                  monthsAgo: 1,
                                  students: [
                                                ("Natalia Roxana", "Cortés", "HIS001"),
                                                ("Óscar Mauricio", "Fuentes", "HIS002"),
                                                ("Paulina Estela", "Acosta", "HIS003"),
                                                ("Quintín Armando", "Salazar", "HIS004"),
                                                ("Renata Isabel", "Paredes", "HIS005"),
                                                ("Sergio Antonio", "Mejía", "HIS006"),
                                                ("Teresa Guadalupe", "Ramos", "HIS007")
                                  ])
                ]

                let calendar = Calendar.current
                return specs.map { spec in
                        let grupo = Grupo(context: context)
                        grupo.nombre = spec.nombre
                        grupo.materia = spec.materia
                        grupo.horario = spec.horario
                        grupo.descripcion = spec.descripcion
                        grupo.docente = docente
                        if let date = calendar.date(byAdding: .month, value: -spec.monthsAgo, to: Date()) {
                                grupo.fechaCreacion = date
                        }
                        for (nombre, apellido, codigo) in spec.students {
                                let est = Estudiante(context: context)
                                est.nombre = nombre
                                est.apellido = apellido
                                est.codigo = codigo
                                est.grupo = grupo
                        }
                        return grupo
                }
        }

        private func createAttendanceRecords(for grupos: [Grupo], in context: NSManagedObjectContext) {
                let calendar = Calendar.current
                var generator = SeededRandom(seed: 7_777_888)

                for grupo in grupos {
                        let students = grupo.estudiantesArray
                        let sessionCount = 2 + Int(generator.nextDouble() * 2.0) // 2 ó 3 sesiones
                        for sessionIndex in 0..<sessionCount {
                                let daysAgo = (sessionIndex + 1) * 3 + Int(generator.nextDouble() * 2.0)
                                guard let fecha = calendar.date(byAdding: .day, value: -daysAgo, to: Date()) else { continue }
                                let normalizedFecha = calendar.startOfDay(for: fecha)
                                for student in students {
                                        let registro = RegistroAsistencia(context: context)
                                        registro.fecha = normalizedFecha
                                        registro.horaRegistro = fecha
                                        registro.estudiante = student
                                        registro.grupo = grupo
                                        let roll = generator.nextDouble() * 100
                                        switch roll {
                                        case ..<70:
                                                registro.estado = AttendanceStatus.presente.rawValue
                                        case ..<85:
                                                registro.estado = AttendanceStatus.ausente.rawValue
                                                registro.notas = "Sin justificación"
                                        case ..<95:
                                                registro.estado = AttendanceStatus.tardanza.rawValue
                                                registro.notas = "Llegó 15 minutos tarde"
                                        default:
                                                registro.estado = AttendanceStatus.justificado.rawValue
                                                registro.notas = "Cita médica"
                                        }
                                }
                        }
                }
        }
}

private struct GroupSpec {
        let nombre: String
        let materia: String
        let horario: String
        let descripcion: String
        let monthsAgo: Int
        let students: [(String, String, String)]
}

private struct SeededRandom {
        private var state: UInt64
        init(seed: UInt64) { state = seed == 0 ? 1 : seed }
        mutating func nextDouble() -> Double {
                state ^= state << 13
                state ^= state >> 7
                state ^= state << 17
                return Double(state % 1_000_000) / 1_000_000.0
        }
}
