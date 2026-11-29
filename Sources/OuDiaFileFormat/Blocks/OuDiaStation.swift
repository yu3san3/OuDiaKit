import OuDiaTree

/// `Eki` ブロック
public struct OuDiaStation: Equatable, Sendable {
    static let blockName = "Eki"

    public var name: String
    public var timeFormat: TimeFormat
    public var scale: Scale
    public var hasBoundaryLine: Bool
    public var downTrainInfoDisplay: TrainInfoDisplay
    public var upTrainInfoDisplay: TrainInfoDisplay

    private let sourceNode: OuDiaNode?

    public init(
        name: String,
        timeFormat: TimeFormat = .departure,
        scale: Scale = .normal,
        hasBoundaryLine: Bool = false,
        downTrainInfoDisplay: TrainInfoDisplay = .anytime,
        upTrainInfoDisplay: TrainInfoDisplay = .anytime
    ) {
        self.name = name
        self.timeFormat = timeFormat
        self.scale = scale
        self.hasBoundaryLine = hasBoundaryLine
        self.downTrainInfoDisplay = downTrainInfoDisplay
        self.upTrainInfoDisplay = upTrainInfoDisplay
        sourceNode = nil
    }

    init(node: OuDiaNode) throws(OuDiaFileFormatError) {
        name = try node.value(
            for: Key.name,
            blockName: Self.blockName
        )
        timeFormat = try node.value(
            for: Key.timeFormat,
            blockName: Self.blockName
        )
        scale = try node.value(
            for: Key.scale,
            blockName: Self.blockName
        )
        hasBoundaryLine = try node.value(
            for: Key.hasBoundaryLine,
            blockName: Self.blockName
        )
        downTrainInfoDisplay = try node.value(
            for: Key.downTrainInfoDisplay,
            blockName: Self.blockName
        )
        upTrainInfoDisplay = try node.value(
            for: Key.upTrainInfoDisplay,
            blockName: Self.blockName
        )
        sourceNode = node
    }

    func node() throws(OuDiaFileFormatError) -> OuDiaNode {
        let origin: OuDiaBlockOrigin = sourceNode == nil ? .created : .loaded
        var node = sourceNode ?? .init()
        try node.setValue(
            name,
            for: Key.name,
            blockOrigin: origin
        )
        try node.setValue(
            timeFormat,
            for: Key.timeFormat,
            blockOrigin: origin
        )
        try node.setValue(
            scale,
            for: Key.scale,
            blockOrigin: origin
        )
        try node.setValue(
            hasBoundaryLine,
            for: Key.hasBoundaryLine,
            blockOrigin: origin
        )
        try node.setValue(
            downTrainInfoDisplay,
            for: Key.downTrainInfoDisplay,
            blockOrigin: origin
        )
        try node.setValue(
            upTrainInfoDisplay,
            for: Key.upTrainInfoDisplay,
            blockOrigin: origin
        )
        return node
    }
}

extension OuDiaStation {
    public enum TimeFormat: String, Sendable {
        case departure = "Jikokukeisiki_Hatsu"
        case arrivalAndDeparture = "Jikokukeisiki_Hatsuchaku"
        case arrivalForDown = "Jikokukeisiki_KudariChaku"
        case arrivalForUp = "Jikokukeisiki_NoboriChaku"
    }

    public enum Scale: String, Sendable {
        case normal = "Ekikibo_Ippan"
        case major = "Ekikibo_Syuyou"
    }

    /// ダイアグラムに列車番号などを出すか
    public enum TrainInfoDisplay: String, Sendable {
        case anytime = "DiagramRessyajouhouHyouji_Anytime"
        case never = "DiagramRessyajouhouHyouji_Not"
    }

    private enum Key {
        static let name = OuDiaKey(
            name: "Ekimei",
            coding: .escapedText,
            presence: .required
        )
        static let timeFormat = OuDiaKey<TimeFormat>(
            name: "Ekijikokukeisiki",
            coding: .rawValue,
            presence: .required
        )
        static let scale = OuDiaKey<Scale>(
            name: "Ekikibo",
            coding: .rawValue,
            presence: .required
        )
        static let hasBoundaryLine = OuDiaKey(
            name: "Kyoukaisen",
            coding: .bool,
            presence: .optional(defaultValue: false)
        )
        static let downTrainInfoDisplay = OuDiaKey<TrainInfoDisplay>(
            name: "DiagramRessyajouhouHyoujiKudari",
            coding: .rawValue,
            presence: .optional(defaultValue: .anytime)
        )
        static let upTrainInfoDisplay = OuDiaKey<TrainInfoDisplay>(
            name: "DiagramRessyajouhouHyoujiNobori",
            coding: .rawValue,
            presence: .optional(defaultValue: .anytime)
        )
    }
}
