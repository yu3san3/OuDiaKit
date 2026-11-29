import OuDiaTree

/// `Ressyasyubetsu` ブロック
public struct OuDiaTrainType: Equatable, Sendable {
    static let blockName = "Ressyasyubetsu"

    public var name: String
    public var shortName: String
    public var timetableTextColor: OuDiaColor
    /// 時刻表の文字に使う、`DispProp` の `JikokuhyouFont` の番号
    public var timetableFontIndex: Int
    public var diagramLineColor: OuDiaColor
    public var diagramLineStyle: LineStyle
    public var isDiagramLineBold: Bool
    public var stopMarkDrawing: StopMarkDrawing

    private let sourceNode: OuDiaNode?

    public init(
        name: String,
        shortName: String = "",
        timetableTextColor: OuDiaColor = .init(red: 0, green: 0, blue: 0),
        timetableFontIndex: Int = 0,
        diagramLineColor: OuDiaColor = .init(red: 0, green: 0, blue: 0),
        diagramLineStyle: LineStyle = .solid,
        isDiagramLineBold: Bool = false,
        stopMarkDrawing: StopMarkDrawing = .onStop
    ) {
        self.name = name
        self.shortName = shortName
        self.timetableTextColor = timetableTextColor
        self.timetableFontIndex = timetableFontIndex
        self.diagramLineColor = diagramLineColor
        self.diagramLineStyle = diagramLineStyle
        self.isDiagramLineBold = isDiagramLineBold
        self.stopMarkDrawing = stopMarkDrawing
        sourceNode = nil
    }

    init(node: OuDiaNode) throws(OuDiaFileFormatError) {
        name = try node.value(
            for: Key.name,
            blockName: Self.blockName
        )
        shortName = try node.value(
            for: Key.shortName,
            blockName: Self.blockName
        )
        timetableTextColor = try node.value(
            for: Key.timetableTextColor,
            blockName: Self.blockName
        )
        timetableFontIndex = try node.value(
            for: Key.timetableFontIndex,
            blockName: Self.blockName
        )
        diagramLineColor = try node.value(
            for: Key.diagramLineColor,
            blockName: Self.blockName
        )
        diagramLineStyle = try node.value(
            for: Key.diagramLineStyle,
            blockName: Self.blockName
        )
        isDiagramLineBold = try node.value(
            for: Key.isDiagramLineBold,
            blockName: Self.blockName
        )
        stopMarkDrawing = try node.value(
            for: Key.stopMarkDrawing,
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
            shortName,
            for: Key.shortName,
            blockOrigin: origin
        )
        try node.setValue(
            timetableTextColor,
            for: Key.timetableTextColor,
            blockOrigin: origin
        )
        try node.setValue(
            timetableFontIndex,
            for: Key.timetableFontIndex,
            blockOrigin: origin
        )
        try node.setValue(
            diagramLineColor,
            for: Key.diagramLineColor,
            blockOrigin: origin
        )
        try node.setValue(
            diagramLineStyle,
            for: Key.diagramLineStyle,
            blockOrigin: origin
        )
        try node.setValue(
            isDiagramLineBold,
            for: Key.isDiagramLineBold,
            blockOrigin: origin
        )
        try node.setValue(
            stopMarkDrawing,
            for: Key.stopMarkDrawing,
            blockOrigin: origin
        )
        return node
    }
}

extension OuDiaTrainType {
    public enum LineStyle: String, Sendable {
        case solid = "SenStyle_Jissen"
        case dashed = "SenStyle_Hasen"
        case dotted = "SenStyle_Tensen"
        case dashDotted = "SenStyle_Ittensasen"
    }

    /// ダイアグラムで、停車駅に印を描くか
    public enum StopMarkDrawing: String, Sendable {
        case onStop = "EStopMarkDrawType_DrawOnStop"
        case never = "EStopMarkDrawType_Nothing"
    }

    private enum Key {
        static let name = OuDiaKey(
            name: "Syubetsumei",
            coding: .escapedText,
            presence: .required
        )
        static let shortName = OuDiaKey(
            name: "Ryakusyou",
            coding: .escapedText,
            presence: .optional(defaultValue: "")
        )
        static let timetableTextColor = OuDiaKey(
            name: "JikokuhyouMojiColor",
            coding: .color,
            presence: .required
        )
        static let timetableFontIndex = OuDiaKey(
            name: "JikokuhyouFontIndex",
            coding: .integer,
            presence: .alwaysWrittenByOuDia(defaultValue: 0)
        )
        static let diagramLineColor = OuDiaKey(
            name: "DiagramSenColor",
            coding: .color,
            presence: .required
        )
        static let diagramLineStyle = OuDiaKey<LineStyle>(
            name: "DiagramSenStyle",
            coding: .rawValue,
            presence: .required
        )
        static let isDiagramLineBold = OuDiaKey(
            name: "DiagramSenIsBold",
            coding: .bool,
            presence: .optional(defaultValue: false)
        )
        static let stopMarkDrawing = OuDiaKey<StopMarkDrawing>(
            name: "StopMarkDrawType",
            coding: .rawValue,
            presence: .alwaysWrittenByOuDia(defaultValue: .onStop)
        )
    }
}
