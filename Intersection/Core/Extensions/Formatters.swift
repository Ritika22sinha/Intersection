import Foundation

enum Formatters {
    static func currency(code: String) -> NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        formatter.maximumFractionDigits = 2
        return formatter
    }

    static func number() -> NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        return formatter
    }

    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}

extension Double {
    func currencyString(code: String) -> String {
        let formatter = Formatters.currency(code: code)
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }

    func numberString() -> String {
        let formatter = Formatters.number()
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}
