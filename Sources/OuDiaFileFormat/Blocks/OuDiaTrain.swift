import OuDiaTree

/// `Ressya` ブロック
public struct OuDiaTrain: Equatable, Sendable {
    static let blockName = "Ressya"
    private static let stationTimesKey = "EkiJikoku"

    /// `OuDiaRoute.trainTypes` の番号
    public var trainTypeIndex: Int
    public var number: String
    public var name: String
    /// 号数
    public var suffixNumber: String
    public var remark: String
    /// 列車の進む順に並べた駅ごとの時刻。下り列車は `OuDiaRoute.stations` の順、上り列車は逆順に対応する。運行しない駅は `nil` にする。
    public var stationTimes: [OuDiaStationTime?]

    private let sourceNode: OuDiaNode?

    public init(
        trainTypeIndex: Int,
        number: String = "",
        name: String = "",
        suffixNumber: String = "",
        remark: String = "",
        stationTimes: [OuDiaStationTime?] = []
    ) {
        self.trainTypeIndex = trainTypeIndex
        self.number = number
        self.name = name
        self.suffixNumber = suffixNumber
        self.remark = remark
        self.stationTimes = stationTimes
        sourceNode = nil
    }

    init(
        node: OuDiaNode,
        listDirection: OuDiaTrainDirection
    ) throws(OuDiaFileFormatError) {
        _ = try node.value(
            for: Key.direction(defaultValue: listDirection),
            blockName: Self.blockName
        )
        let stationTimesText = try node.value(
            for: Key.stationTimes,
            blockName: Self.blockName
        )
        var stationTimes: [OuDiaStationTime?] = []
        for token in Self.tokens(of: stationTimesText) {
            stationTimes.append(try Self.stationTime(fromToken: token))
        }

        trainTypeIndex = try node.value(
            for: Key.trainTypeIndex,
            blockName: Self.blockName
        )
        number = try node.value(
            for: Key.number,
            blockName: Self.blockName
        )
        name = try node.value(
            for: Key.name,
            blockName: Self.blockName
        )
        suffixNumber = try node.value(
            for: Key.suffixNumber,
            blockName: Self.blockName
        )
        remark = try node.value(
            for: Key.remark,
            blockName: Self.blockName
        )
        self.stationTimes = stationTimes
        sourceNode = node
    }

    func node(listDirection: OuDiaTrainDirection) throws(OuDiaFileFormatError) -> OuDiaNode {
        let origin: OuDiaBlockOrigin = sourceNode == nil ? .created : .loaded
        var node = sourceNode ?? .init()
        try node.setValue(
            listDirection,
            for: Key.direction(defaultValue: listDirection),
            blockOrigin: origin
        )
        try node.setValue(
            trainTypeIndex,
            for: Key.trainTypeIndex,
            blockOrigin: origin
        )
        try node.setValue(
            number,
            for: Key.number,
            blockOrigin: origin
        )
        try node.setValue(
            name,
            for: Key.name,
            blockOrigin: origin
        )
        try node.setValue(
            suffixNumber,
            for: Key.suffixNumber,
            blockOrigin: origin
        )
        try node.setValue(
            try stationTimesText(),
            for: Key.stationTimes,
            blockOrigin: origin
        )
        try node.setValue(
            remark,
            for: Key.remark,
            blockOrigin: origin
        )
        return node
    }

    private func stationTimesText() throws(OuDiaFileFormatError) -> String {
        let originalText = sourceNode?
            .value(forKey: Self.stationTimesKey)
            .flatMap(OuDiaTextEncoding.string(from:))
        let originalTokens = originalText.map(Self.tokens) ?? []
        var tokens: [String] = []
        for (index, stationTime) in stationTimes.enumerated() {
            let originalToken = originalTokens.indices.contains(index) ? originalTokens[index] : nil
            let originalStationTime = try originalToken.map(Self.stationTime(fromToken:))
            if
                let originalToken,
                originalStationTime == stationTime
            {
                tokens.append(originalToken)
                continue
            }
            tokens.append(Self.token(of: stationTime))
        }
        while tokens.last == "" && tokens.count > originalTokens.count {
            tokens.removeLast()
        }
        return tokens.joined(separator: ",")
    }

    private static func tokens(of stationTimesText: String) -> [String] {
        stationTimesText.split(
            separator: ",",
            omittingEmptySubsequences: false
        )
        .map(String.init)
    }

    private static func stationTime(fromToken token: String) throws(OuDiaFileFormatError) -> OuDiaStationTime? {
        let parts = token.split(
            separator: ";",
            maxSplits: 1,
            omittingEmptySubsequences: false
        )
        let handlingText = String(parts[0])
        let timesText = parts.count > 1 ? String(parts[1]) : ""

        let isNotOperated = handlingText.isEmpty || handlingText == "0"
        guard !isNotOperated else { return nil }

        let handling = OuDiaStationTime.Handling(rawValue: handlingText)
        guard let handling else {
            throw .invalidValue(
                key: stationTimesKey,
                value: token
            )
        }

        let timeTexts = timesText.split(
            separator: "/",
            maxSplits: 1,
            omittingEmptySubsequences: false
        )
        .map(String.init)
        let hasArrival = timeTexts.count == 2
        let arrivalText = hasArrival ? timeTexts[0] : ""
        let departureText = timeTexts.last ?? ""

        return .init(
            handling: handling,
            arrival: try time(fromText: arrivalText, token: token),
            departure: try time(fromText: departureText, token: token)
        )
    }

    private static func token(of stationTime: OuDiaStationTime?) -> String {
        guard let stationTime else { return "" }

        let handlingText = stationTime.handling.rawValue
        let arrivalText = stationTime.arrival?.ouDiaText
        let departureText = stationTime.departure?.ouDiaText ?? ""

        if let arrivalText {
            return "\(handlingText);\(arrivalText)/\(departureText)"
        }
        if departureText.isEmpty {
            return handlingText
        }
        return "\(handlingText);\(departureText)"
    }

    private static func time(
        fromText text: String,
        token: String
    ) throws(OuDiaFileFormatError) -> OuDiaTime? {
        guard !text.isEmpty else { return nil }

        let time = OuDiaTime(ouDiaText: text)
        guard let time else {
            throw .invalidValue(
                key: stationTimesKey,
                value: token
            )
        }

        return time
    }
}

extension OuDiaTrain {
    private enum Key {
        static let trainTypeIndex = OuDiaKey(
            name: "Syubetsu",
            coding: .integer,
            presence: .alwaysWrittenByOuDia(defaultValue: 0)
        )
        static let number = OuDiaKey(
            name: "Ressyabangou",
            coding: .escapedText,
            presence: .optional(defaultValue: "")
        )
        static let name = OuDiaKey(
            name: "Ressyamei",
            coding: .escapedText,
            presence: .optional(defaultValue: "")
        )
        static let suffixNumber = OuDiaKey(
            name: "Gousuu",
            coding: .escapedText,
            presence: .optional(defaultValue: "")
        )
        static let stationTimes = OuDiaKey(
            name: stationTimesKey,
            coding: .plainText,
            presence: .alwaysWrittenByOuDia(defaultValue: "")
        )
        static let remark = OuDiaKey(
            name: "Bikou",
            coding: .escapedText,
            presence: .optional(defaultValue: "")
        )

        static func direction(defaultValue: OuDiaTrainDirection) -> OuDiaKey<OuDiaTrainDirection> {
            .init(
                name: "Houkou",
                coding: .rawValue,
                presence: .alwaysWrittenByOuDia(defaultValue: defaultValue)
            )
        }
    }
}

enum OuDiaTrainDirection: String, CaseIterable, Sendable {
    case down = "Kudari"
    case up = "Nobori"
}
