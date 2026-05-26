import Foundation
import SwiftUI

public enum AppConstants {

        public static let APP_NAME = "AttendancePro"
        public static let APP_VERSION = "1.0.0"
        public static let BUNDLE_ID = "com.unicaes.attendancepro"

        public static let MAX_STUDENTS_PER_GROUP = 50
        public static let MAX_NAME_LENGTH = 50
        public static let MIN_NAME_LENGTH = 2
        public static let MAX_CODE_LENGTH = 20
        public static let MIN_CODE_LENGTH = 3

        public static let PDF_PAGE_WIDTH: CGFloat = 595.0
        public static let PDF_PAGE_HEIGHT: CGFloat = 842.0
        public static let PDF_MARGIN: CGFloat = 50.0

        public static let PHOTO_MAX_DIMENSION: CGFloat = 800.0
        public static let PHOTO_COMPRESSION: CGFloat = 0.7

        public static let SUPPORTED_LANGUAGES = ["es", "en", "pt"]
        public static let DEFAULT_LANGUAGE = "es"

        public enum UserDefaultsKey {
                public static let SELECTED_LANGUAGE = "selected_language"
                public static let LAST_GROUP_ID = "last_group_id"
                public static let FACE_ID_ENABLED = "face_id_enabled"
                public static let ONBOARDING_COMPLETED = "onboarding_completed"
        }

        public enum FileName {
                public static let CORE_DATA_MODEL = "AttendancePro"
                public static let PHOTOS_DIRECTORY = "StudentPhotos"
                public static let REPORTS_DIRECTORY = "Reports"
        }
}
