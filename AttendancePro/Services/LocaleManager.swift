import Foundation
import SwiftUI

/**
 * CLASE: LocaleManager
 *
 * DESCRIPCIÓN: Permite cambiar el idioma de la app en runtime entre los
 *              idiomas soportados (es, en, pt). Persiste la selección
 *              en UserDefaults bajo AppleLanguages para que iOS la aplique
 *              en el siguiente lanzamiento, y publica el cambio actual
 *              para que las vistas se actualicen sin reiniciar.
 *
 * ENTRADAS: Código de idioma ("es" | "en" | "pt").
 *
 * SALIDAS: Idioma actual y notificación a observadores SwiftUI.
 *
 * RETORNO: N/A
 *
 * VARIABLES LOCALES:
 *    - currentLanguage: String - Publicado para la UI
 *
 * FECHA: 23 Mayo 2026
 *
 * AUTOR: Equipo AttendancePro
 *
 * RUTINAS LLAMADAS:
 *    - UserDefaults.standard.set(_:forKey:)
 *    - Bundle.localized(for:)
 */
public final class LocaleManager: ObservableObject {

        public static let shared = LocaleManager()

        @Published public private(set) var currentLanguage: String

        private init() {
                let stored = UserDefaults.standard.string(forKey: AppConstants.UserDefaultsKey.SELECTED_LANGUAGE)
                let detected = stored ?? Locale.preferredLanguages.first?.prefix(2).description
                let normalized = detected.flatMap { code in
                        AppConstants.SUPPORTED_LANGUAGES.contains(code) ? code : nil
                } ?? AppConstants.DEFAULT_LANGUAGE
                currentLanguage = normalized
        }

        public func setLanguage(_ code: String) {
                guard AppConstants.SUPPORTED_LANGUAGES.contains(code) else { return }
                currentLanguage = code
                UserDefaults.standard.set(code, forKey: AppConstants.UserDefaultsKey.SELECTED_LANGUAGE)
                UserDefaults.standard.set([code], forKey: "AppleLanguages")
        }

        public func localized(_ key: String) -> String {
                guard let path = Bundle.main.path(forResource: currentLanguage, ofType: "lproj"),
                      let bundle = Bundle(path: path) else {
                        return NSLocalizedString(key, comment: "")
                }
                return bundle.localizedString(forKey: key, value: nil, table: nil)
        }

        public var currentLocale: Locale {
                return Locale(identifier: currentLanguage)
        }
}
