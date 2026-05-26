import XCTest
@testable import AttendancePro

final class ValidationTests: XCTestCase {

        func test_validateName_rejects_short() {
                let result = ValidationManager.shared.validateName("A")
                if case .success = result { XCTFail("Should fail") }
        }

        func test_validateName_accepts_normal() {
                let result = ValidationManager.shared.validateName("Ana")
                if case .failure(let err) = result { XCTFail("Should succeed: \(err)") }
        }

        func test_validateName_rejects_too_long() {
                let long = String(repeating: "a", count: AppConstants.MAX_NAME_LENGTH + 1)
                let result = ValidationManager.shared.validateName(long)
                if case .success = result { XCTFail("Should fail") }
        }

        func test_validateEmail_accepts_well_formed() {
                let result = ValidationManager.shared.validateEmail("user@example.com")
                if case .failure(let err) = result { XCTFail("Should succeed: \(err)") }
        }

        func test_validateEmail_rejects_malformed() {
                let result = ValidationManager.shared.validateEmail("not-an-email")
                if case .success = result { XCTFail("Should fail") }
        }

        func test_validateEmail_allows_empty_when_optional() {
                let result = ValidationManager.shared.validateEmail("", allowEmpty: true)
                if case .failure(let err) = result { XCTFail("Should succeed: \(err)") }
        }

        func test_validateDateRange_rejects_inverted() {
                let now = Date()
                let yesterday = now.adding(days: -1)
                let result = ValidationManager.shared.validateDateRange(desde: now, hasta: yesterday)
                if case .success = result { XCTFail("Should fail") }
        }

        func test_string_isBlank_treats_whitespace_as_empty() {
                XCTAssertTrue("   ".isBlank)
                XCTAssertTrue("".isBlank)
                XCTAssertFalse(" a ".isBlank)
        }

        func test_string_initials_first_letter_of_first_and_last() {
                XCTAssertEqual("Ana García".initials, "AG")
                XCTAssertEqual("Carlos".initials, "C")
                XCTAssertEqual("".initials, "")
        }

        func test_attendance_stats_compute_percentages() {
                let stats = AttendanceStats(total: 4, presente: 2, ausente: 1, tardanza: 1, justificado: 0)
                XCTAssertEqual(stats.presentePct, 50.0)
                XCTAssertEqual(stats.ausentePct, 25.0)
                XCTAssertEqual(stats.justificadoPct, 0.0)
        }
}
