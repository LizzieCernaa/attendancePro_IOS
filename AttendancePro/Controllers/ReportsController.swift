import Foundation

/**
 * CLASE: ReportsController
 *
 * DESCRIPCIÓN: Coordina la generación de reportes de asistencia.
 *              Valida el rango de fechas, llama a PDFGenerator y expone
 *              al view la URL del último PDF generado para compartir.
 *
 * ENTRADAS:
 *    - grupo: Grupo del que generar reporte.
 *    - desde / hasta: Date.
 *
 * SALIDAS: URL del PDF + estadísticas resumidas para la UI.
 *
 * RETORNO: Result<URL, AttendanceError>
 *
 * VARIABLES LOCALES:
 *    - lastReportURL: URL? publicado a la vista
 *    - currentStats: AttendanceStats? publicado
 *
 * FECHA: 23 Mayo 2026
 *
 * AUTOR: Equipo AttendancePro
 *
 * RUTINAS LLAMADAS:
 *    - ValidationManager.shared.validateDateRange(desde:hasta:)
 *    - PDFGenerator.shared.generateAttendanceReport(for:from:to:)
 *    - AttendanceHelper.stats(from:)
 */
public final class ReportsController: ObservableObject {

        @Published public var lastReportURL: URL?
        @Published public var currentStats: AttendanceStats?
        @Published public var isGenerating: Bool = false

        public init() { }

        public func computeStats(for grupo: Grupo, from desde: Date, to hasta: Date) {
                let registros = CoreDataManager.shared.fetchRegistros(grupo: grupo, desde: desde.startOfDay, hasta: hasta.endOfDay)
                currentStats = AttendanceHelper.stats(from: registros)
        }

        public func generatePDF(for grupo: Grupo, from desde: Date, to hasta: Date) -> Result<URL, AttendanceError> {
                if case .failure(let err) = ValidationManager.shared.validateDateRange(desde: desde, hasta: hasta) {
                        return .failure(err)
                }
                isGenerating = true
                defer { isGenerating = false }

                guard let url = PDFGenerator.shared.generateAttendanceReport(for: grupo, from: desde, to: hasta) else {
                        return .failure(.persistenceFailed("No se pudo generar el PDF"))
                }
                lastReportURL = url
                computeStats(for: grupo, from: desde, to: hasta)
                return .success(url)
        }
}
