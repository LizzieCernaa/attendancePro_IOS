import Foundation

public extension Date {

        func formattedShort(locale: Locale = .current) -> String {
                let formatter = DateFormatter()
                formatter.locale = locale
                formatter.dateStyle = .short
                formatter.timeStyle = .none
                return formatter.string(from: self)
        }

        func formattedMedium(locale: Locale = .current) -> String {
                let formatter = DateFormatter()
                formatter.locale = locale
                formatter.dateStyle = .medium
                formatter.timeStyle = .none
                return formatter.string(from: self)
        }

        func formattedLong(locale: Locale = .current) -> String {
                let formatter = DateFormatter()
                formatter.locale = locale
                formatter.dateStyle = .long
                formatter.timeStyle = .none
                return formatter.string(from: self)
        }

        func formattedTime(locale: Locale = .current) -> String {
                let formatter = DateFormatter()
                formatter.locale = locale
                formatter.dateStyle = .none
                formatter.timeStyle = .short
                return formatter.string(from: self)
        }

        func isSameDay(as other: Date) -> Bool {
                return Calendar.current.isDate(self, inSameDayAs: other)
        }

        var startOfDay: Date {
                return Calendar.current.startOfDay(for: self)
        }

        var endOfDay: Date {
                var components = DateComponents()
                components.day = 1
                components.second = -1
                return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
        }

        func adding(days: Int) -> Date {
                return Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
        }

        var iso8601Filename: String {
                let formatter = ISO8601DateFormatter()
                formatter.formatOptions = [.withFullDate]
                return formatter.string(from: self).replacingOccurrences(of: "-", with: "")
        }
}
