import Foundation
import UIKit

/**
 * CLASE: ImageManager
 *
 * DESCRIPCIÓN: Gestiona almacenamiento local de fotos de estudiantes.
 *              Comprime imágenes, las redimensiona y persiste en el
 *              directorio Documents/StudentPhotos. Devuelve el path
 *              relativo para guardar en Core Data.
 *
 * ENTRADAS: UIImage del usuario (cámara/galería).
 *
 * SALIDAS: Path relativo dentro de Documents o UIImage cargada.
 *
 * RETORNO: String? / UIImage? según método.
 *
 * VARIABLES LOCALES:
 *    - photosDirectory: URL - Carpeta destino dentro de Documents
 *
 * FECHA: 23 Mayo 2026
 *
 * AUTOR: Equipo AttendancePro
 *
 * RUTINAS LLAMADAS:
 *    - FileManager.default.createDirectory
 *    - UIImage.jpegData(compressionQuality:)
 */
public final class ImageManager {

        public static let shared = ImageManager()
        private init() { ensureDirectoryExists() }

        private var photosDirectory: URL {
                let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                return docs.appendingPathComponent(AppConstants.FileName.PHOTOS_DIRECTORY, isDirectory: true)
        }

        private func ensureDirectoryExists() {
                let url = photosDirectory
                if !FileManager.default.fileExists(atPath: url.path) {
                        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
                }
        }

        public func savePhoto(_ image: UIImage, for studentId: UUID) -> String? {
                let resized = resize(image, maxDimension: AppConstants.PHOTO_MAX_DIMENSION)
                guard let data = resized.jpegData(compressionQuality: AppConstants.PHOTO_COMPRESSION) else {
                        return nil
                }
                let filename = "\(studentId.uuidString).jpg"
                let url = photosDirectory.appendingPathComponent(filename)
                do {
                        try data.write(to: url, options: .atomic)
                        return "\(AppConstants.FileName.PHOTOS_DIRECTORY)/\(filename)"
                } catch {
                        return nil
                }
        }

        public func loadPhoto(relativePath: String?) -> UIImage? {
                guard let relativePath = relativePath, !relativePath.isEmpty else { return nil }
                let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let url = docs.appendingPathComponent(relativePath)
                return UIImage(contentsOfFile: url.path)
        }

        @discardableResult
        public func deletePhoto(relativePath: String?) -> Bool {
                guard let relativePath = relativePath else { return false }
                let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let url = docs.appendingPathComponent(relativePath)
                do {
                        try FileManager.default.removeItem(at: url)
                        return true
                } catch {
                        return false
                }
        }

        private func resize(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
                let w = image.size.width
                let h = image.size.height
                let scale = min(maxDimension / w, maxDimension / h, 1.0)
                if scale >= 1.0 { return image }
                let newSize = CGSize(width: w * scale, height: h * scale)
                let renderer = UIGraphicsImageRenderer(size: newSize)
                return renderer.image { _ in
                        image.draw(in: CGRect(origin: .zero, size: newSize))
                }
        }
}
