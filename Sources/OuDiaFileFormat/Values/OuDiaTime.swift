import Foundation

/// `.oud` の時刻。日付を持たず、0:00:00 から 23:59:59 までを表す。
public struct OuDiaTime: Hashable, Sendable {
    public static let midnight = OuDiaTime(hour: 0, minute: 0)!

    public let hour: Int
    public let minute: Int
    public let second: Int

    public init?(
        hour: Int,
        minute: Int,
        second: Int = 0
    ) {
        let isWithinOneDay =
            (0..<24).contains(hour)
            && (0..<60).contains(minute)
            && (0..<60).contains(second)
        guard isWithinOneDay else { return nil }

        self.hour = hour
        self.minute = minute
        self.second = second
    }
}

extension OuDiaTime {
    var ouDiaText: String {
        let hourAndMinute = String(
            format: "%d%02d",
            hour,
            minute
        )
        guard second != 0 else { return hourAndMinute }

        return hourAndMinute + String(format: "%02d", second)
    }

    init?(ouDiaText text: String) {
        let isDigitsOnly =
            !text.isEmpty
            && text.allSatisfy(\.isASCII)
            && text.allSatisfy(\.isNumber)
        let hasSeconds = text.count >= 5
        let hourDigitCount = text.count - (hasSeconds ? 4 : 2)
        let hasValidHourDigitCount = (1...2).contains(hourDigitCount)
        guard
            isDigitsOnly,
            hasValidHourDigitCount
        else { return nil }

        let hour = Int(text.prefix(hourDigitCount))
        let minute = Int(text.dropFirst(hourDigitCount).prefix(2))
        let second = hasSeconds ? Int(text.suffix(2)) : 0
        guard
            let hour,
            let minute,
            let second
        else { return nil }

        self.init(
            hour: hour,
            minute: minute,
            second: second
        )
    }
}
