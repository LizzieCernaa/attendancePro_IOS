import Foundation

public extension String {

        var trimmed: String {
                return trimmingCharacters(in: .whitespacesAndNewlines)
        }

        var isBlank: Bool {
                return trimmed.isEmpty
        }

        var isValidEmail: Bool {
                let pattern = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
                return range(of: pattern, options: .regularExpression) != nil
        }

        func localized(comment: String = "") -> String {
                return NSLocalizedString(self, comment: comment)
        }

        func truncated(to length: Int, trailing: String = "…") -> String {
                guard count > length else { return self }
                return String(prefix(length)) + trailing
        }

        var initials: String {
                let parts = trimmed.split(separator: " ")
                let first = parts.first?.first.map(String.init) ?? ""
                let last = parts.dropFirst().first?.first.map(String.init) ?? ""
                return (first + last).uppercased()
        }
}
