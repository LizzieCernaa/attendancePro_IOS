import Foundation
import UIKit
import PDFKit

/**
 * CLASE: PDFGenerator
 *
 * DESCRIPCIÓN: Genera reportes PDF profesionales de asistencia en formato A4.
 *              Cada PDF incluye: encabezado con datos del grupo, tabla de
 *              registros agrupada por fecha y bloque de estadísticas
 *              (% presente / ausente / tardanza / justificado).
 *
 * ENTRADAS:
 *    - grupo: Grupo - Grupo del que se genera reporte.
 *    - desde / hasta: Date - Rango de fechas.
 *
 * SALIDAS: Archivo PDF persistido en Documents/Reports y devolución de URL.
 *
 * RETORNO: URL? con el PDF generado o nil si falla.
 *
 * VARIABLES LOCALES:
 *    - renderer: UIGraphicsPDFRenderer
 *    - pdfData: Data
 *    - yPosition: CGFloat - Cursor vertical durante el render
 *
 * FECHA: 23 Mayo 2026
 *
 * AUTOR: Equipo AttendancePro
 *
 * RUTINAS LLAMADAS:
 *    - CoreDataManager.shared.fetchRegistros(grupo:desde:hasta:)
 *    - AttendanceHelper.stats(from:)
 *    - drawHeader / drawTable / drawStatistics
 */
public final class PDFGenerator {

        public static let shared = PDFGenerator()
        private init() { ensureDirectoryExists() }

        private let titleFont = UIFont.boldSystemFont(ofSize: 22)
        private let subtitleFont = UIFont.systemFont(ofSize: 14)
        private let headerFont = UIFont.boldSystemFont(ofSize: 11)
        private let bodyFont = UIFont.systemFont(ofSize: 10)
        private let statFont = UIFont.boldSystemFont(ofSize: 12)

        private var reportsDirectory: URL {
                let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                return docs.appendingPathComponent(AppConstants.FileName.REPORTS_DIRECTORY, isDirectory: true)
        }

        private func ensureDirectoryExists() {
                let url = reportsDirectory
                if !FileManager.default.fileExists(atPath: url.path) {
                        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
                }
        }

        public func generateAttendanceReport(for grupo: Grupo, from desde: Date, to hasta: Date) -> URL? {
                let registros = CoreDataManager.shared.fetchRegistros(grupo: grupo, desde: desde.startOfDay, hasta: hasta.endOfDay)
                let pageRect = CGRect(x: 0, y: 0, width: AppConstants.PDF_PAGE_WIDTH, height: AppConstants.PDF_PAGE_HEIGHT)
                let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

                let pdfData = renderer.pdfData { ctx in
                        ctx.beginPage()
                        var y: CGFloat = AppConstants.PDF_MARGIN

                        y = drawHeader(grupo: grupo, desde: desde, hasta: hasta, at: y, pageRect: pageRect)
                        y += 20
                        y = drawTable(registros: registros, grupo: grupo, at: y, in: ctx, pageRect: pageRect)
                        y += 20
                        drawStatistics(for: registros, at: y, pageRect: pageRect)
                }

                let filename = "Reporte_\(grupo.nombre.replacingOccurrences(of: " ", with: "_"))_\(Date().iso8601Filename).pdf"
                let url = reportsDirectory.appendingPathComponent(filename)
                do {
                        try pdfData.write(to: url)
                        return url
                } catch {
                        return nil
                }
        }

        private func drawHeader(grupo: Grupo, desde: Date, hasta: Date, at y: CGFloat, pageRect: CGRect) -> CGFloat {
                var cursor = y
                let margin = AppConstants.PDF_MARGIN
                let usable = pageRect.width - margin * 2

                let title = "Reporte de Asistencia"
                title.draw(at: CGPoint(x: margin, y: cursor), withAttributes: [.font: titleFont, .foregroundColor: UIColor.label])
                cursor += 30

                let subtitle = "Grupo: \(grupo.nombre)  •  Materia: \(grupo.materia)"
                subtitle.draw(at: CGPoint(x: margin, y: cursor), withAttributes: [.font: subtitleFont, .foregroundColor: UIColor.secondaryLabel])
                cursor += 20

                let range = "Período: \(desde.formattedMedium()) — \(hasta.formattedMedium())"
                range.draw(at: CGPoint(x: margin, y: cursor), withAttributes: [.font: subtitleFont, .foregroundColor: UIColor.secondaryLabel])
                cursor += 24

                let line = UIBezierPath()
                line.move(to: CGPoint(x: margin, y: cursor))
                line.addLine(to: CGPoint(x: margin + usable, y: cursor))
                UIColor.separator.setStroke()
                line.lineWidth = 0.5
                line.stroke()

                return cursor + 6
        }

        private func drawTable(registros: [RegistroAsistencia], grupo: Grupo, at y: CGFloat, in ctx: UIGraphicsPDFRendererContext, pageRect: CGRect) -> CGFloat {
                let margin = AppConstants.PDF_MARGIN
                let usable = pageRect.width - margin * 2
                let colWidths: [CGFloat] = [usable * 0.20, usable * 0.40, usable * 0.20, usable * 0.20]
                let headers = ["Fecha", "Estudiante", "Estado", "Hora"]
                var cursor = y

                for (i, h) in headers.enumerated() {
                        let x = margin + colWidths.prefix(i).reduce(0, +)
                        h.draw(at: CGPoint(x: x, y: cursor), withAttributes: [.font: headerFont, .foregroundColor: UIColor.label])
                }
                cursor += 18

                let sorted = registros.sorted { $0.fecha < $1.fecha }
                for r in sorted {
                        if cursor > pageRect.height - margin - 40 {
                                ctx.beginPage()
                                cursor = margin
                        }
                        let row: [String] = [
                                r.fecha.formattedShort(),
                                r.estudiante?.nombreCompleto ?? "—",
                                r.attendanceStatus.localizedTitle,
                                r.horaRegistro.formattedTime()
                        ]
                        for (i, value) in row.enumerated() {
                                let x = margin + colWidths.prefix(i).reduce(0, +)
                                value.draw(at: CGPoint(x: x, y: cursor), withAttributes: [.font: bodyFont, .foregroundColor: UIColor.label])
                        }
                        cursor += 14
                }
                return cursor
        }

        private func drawStatistics(for registros: [RegistroAsistencia], at y: CGFloat, pageRect: CGRect) {
                let margin = AppConstants.PDF_MARGIN
                let stats = AttendanceHelper.stats(from: registros)
                var cursor = y

                "Estadísticas".draw(at: CGPoint(x: margin, y: cursor), withAttributes: [.font: statFont, .foregroundColor: UIColor.label])
                cursor += 20

                let lines = [
                        String(format: "Total registros: %d", stats.total),
                        String(format: "Presente: %d (%.1f%%)", stats.presente, stats.presentePct),
                        String(format: "Ausente: %d (%.1f%%)", stats.ausente, stats.ausentePct),
                        String(format: "Tardanza: %d (%.1f%%)", stats.tardanza, stats.tardanzaPct),
                        String(format: "Justificado: %d (%.1f%%)", stats.justificado, stats.justificadoPct)
                ]
                for line in lines {
                        line.draw(at: CGPoint(x: margin, y: cursor), withAttributes: [.font: bodyFont, .foregroundColor: UIColor.label])
                        cursor += 14
                }
        }
}
