import Foundation

public struct AttendanceStats {
        public let total: Int
        public let presente: Int
        public let ausente: Int
        public let tardanza: Int
        public let justificado: Int

        public var presentePct: Double {
                return total == 0 ? 0 : Double(presente) / Double(total) * 100
        }

        public var ausentePct: Double {
                return total == 0 ? 0 : Double(ausente) / Double(total) * 100
        }

        public var tardanzaPct: Double {
                return total == 0 ? 0 : Double(tardanza) / Double(total) * 100
        }

        public var justificadoPct: Double {
                return total == 0 ? 0 : Double(justificado) / Double(total) * 100
        }
}

public enum AttendanceHelper {

        public static func stats(from registros: [RegistroAsistencia]) -> AttendanceStats {
                var p = 0, a = 0, t = 0, j = 0
                for r in registros {
                        switch r.attendanceStatus {
                        case .presente: p += 1
                        case .ausente: a += 1
                        case .tardanza: t += 1
                        case .justificado: j += 1
                        }
                }
                return AttendanceStats(total: registros.count, presente: p, ausente: a, tardanza: t, justificado: j)
        }

        public static func groupByDate(_ registros: [RegistroAsistencia]) -> [(date: Date, items: [RegistroAsistencia])] {
                let grouped = Dictionary(grouping: registros) { $0.fecha.startOfDay }
                return grouped
                        .map { (date: $0.key, items: $0.value) }
                        .sorted { $0.date > $1.date }
        }
}
