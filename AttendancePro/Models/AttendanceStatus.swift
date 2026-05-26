import Foundation
import SwiftUI

public enum AttendanceStatus: String, CaseIterable, Identifiable {
        case presente = "presente"
        case ausente = "ausente"
        case tardanza = "tardanza"
        case justificado = "justificado"

        public var id: String { rawValue }

        public var localizedTitle: String {
                switch self {
                case .presente: return NSLocalizedString("status.presente", value: "Presente", comment: "")
                case .ausente: return NSLocalizedString("status.ausente", value: "Ausente", comment: "")
                case .tardanza: return NSLocalizedString("status.tardanza", value: "Tardanza", comment: "")
                case .justificado: return NSLocalizedString("status.justificado", value: "Justificado", comment: "")
                }
        }

        public var color: Color {
                switch self {
                case .presente: return .green
                case .ausente: return .red
                case .tardanza: return .orange
                case .justificado: return .blue
                }
        }

        public var systemImage: String {
                switch self {
                case .presente: return "checkmark.circle.fill"
                case .ausente: return "xmark.circle.fill"
                case .tardanza: return "clock.fill"
                case .justificado: return "doc.text.fill"
                }
        }

        public var letterCode: String {
                switch self {
                case .presente: return "P"
                case .ausente: return "A"
                case .tardanza: return "T"
                case .justificado: return "J"
                }
        }
}

public enum AttendanceError: Error, Equatable {
        case duplicateAttendance
        case noStudents
        case invalidGroup
        case persistenceFailed(String)
        case validationFailed(String)

        public var localizedDescription: String {
                switch self {
                case .duplicateAttendance:
                        return NSLocalizedString("error.duplicate_attendance", value: "Ya existe asistencia para esa fecha", comment: "")
                case .noStudents:
                        return NSLocalizedString("error.no_students", value: "El grupo no tiene estudiantes activos", comment: "")
                case .invalidGroup:
                        return NSLocalizedString("error.invalid_group", value: "Grupo inválido", comment: "")
                case .persistenceFailed(let detail):
                        return String(format: NSLocalizedString("error.persistence", value: "Error al guardar: %@", comment: ""), detail)
                case .validationFailed(let detail):
                        return String(format: NSLocalizedString("error.validation", value: "Validación fallida: %@", comment: ""), detail)
                }
        }
}
