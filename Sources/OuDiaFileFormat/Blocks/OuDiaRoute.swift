import OuDiaTree

/// `Rosen` ブロック
public struct OuDiaRoute: Equatable, Sendable {
    static let blockName = "Rosen"

    public var name: String
    public var stations: [OuDiaStation]
    public var trainTypes: [OuDiaTrainType]
    public var timetables: [OuDiaTimetable]
    /// ダイアグラムの左端の時刻
    public var diagramStartTime: OuDiaTime
    /// 列車の走らない駅間に使う、ダイアグラムの駅間の高さ。ファイルの値をそのまま持つ
    public var defaultDiagramStationSpacing: Int
    public var comment: String

    private let sourceNode: OuDiaNode?

    public init(
        name: String,
        stations: [OuDiaStation] = [],
        trainTypes: [OuDiaTrainType] = [],
        timetables: [OuDiaTimetable] = [],
        diagramStartTime: OuDiaTime = .midnight,
        defaultDiagramStationSpacing: Int = Self.ouDiaDefaultDiagramStationSpacing,
        comment: String = ""
    ) {
        self.name = name
        self.stations = stations
        self.trainTypes = trainTypes
        self.timetables = timetables
        self.diagramStartTime = diagramStartTime
        self.defaultDiagramStationSpacing = defaultDiagramStationSpacing
        self.comment = comment
        sourceNode = nil
    }

    init(node: OuDiaNode) throws(OuDiaFileFormatError) {
        name = try node.value(
            for: Key.name,
            blockName: Self.blockName
        )

        stations = []
        for stationNode in node.blocks(named: OuDiaStation.blockName) {
            stations.append(try .init(node: stationNode))
        }

        trainTypes = []
        for trainTypeNode in node.blocks(named: OuDiaTrainType.blockName) {
            trainTypes.append(try .init(node: trainTypeNode))
        }

        timetables = []
        for timetableNode in node.blocks(named: OuDiaTimetable.blockName) {
            timetables.append(try .init(node: timetableNode))
        }

        diagramStartTime = try node.value(
            for: Key.diagramStartTime,
            blockName: Self.blockName
        )
        defaultDiagramStationSpacing = try node.value(
            for: Key.defaultDiagramStationSpacing,
            blockName: Self.blockName
        )
        comment = try node.value(
            for: Key.comment,
            blockName: Self.blockName
        )
        sourceNode = node

        try validateTrains()
    }

    func node() throws(OuDiaFileFormatError) -> OuDiaNode {
        try validateTrains()

        var stationNodes: [OuDiaNode] = []
        for station in stations {
            stationNodes.append(try station.node())
        }
        var trainTypeNodes: [OuDiaNode] = []
        for trainType in trainTypes {
            trainTypeNodes.append(try trainType.node())
        }
        var timetableNodes: [OuDiaNode] = []
        for timetable in timetables {
            timetableNodes.append(try timetable.node())
        }

        let origin: OuDiaBlockOrigin = sourceNode == nil ? .created : .loaded
        var node = sourceNode ?? .init()
        try node.setValue(
            name,
            for: Key.name,
            blockOrigin: origin
        )
        node.replaceBlocks(
            named: OuDiaStation.blockName,
            with: stationNodes,
            insertingBefore: [
                OuDiaTrainType.blockName,
                OuDiaTimetable.blockName,
            ]
        )
        node.replaceBlocks(
            named: OuDiaTrainType.blockName,
            with: trainTypeNodes,
            insertingBefore: [OuDiaTimetable.blockName]
        )
        node.replaceBlocks(
            named: OuDiaTimetable.blockName,
            with: timetableNodes
        )
        try node.setValue(
            diagramStartTime,
            for: Key.diagramStartTime,
            blockOrigin: origin
        )
        try node.setValue(
            defaultDiagramStationSpacing,
            for: Key.defaultDiagramStationSpacing,
            blockOrigin: origin
        )
        try node.setValue(
            comment,
            for: Key.comment,
            blockOrigin: origin
        )
        return node
    }

    private func validateTrains() throws(OuDiaFileFormatError) {
        for train in timetables.flatMap(\.allTrains) {
            let isKnownTrainType = trainTypes.indices.contains(train.trainTypeIndex)
            guard isKnownTrainType else {
                throw .trainTypeIndexOutOfRange(
                    index: train.trainTypeIndex
                )
            }

            let lastOperatedIndex = train.stationTimes.lastIndex { $0 != nil }
            let operatedStationCount = lastOperatedIndex.map { $0 + 1 } ?? 0
            guard operatedStationCount <= stations.count else {
                throw .tooManyStationTimes(
                    count: operatedStationCount,
                    stationCount: stations.count
                )
            }
        }
    }
}

extension OuDiaRoute {
    /// OuDia が新しいファイルに書く `defaultDiagramStationSpacing` の値
    public static let ouDiaDefaultDiagramStationSpacing = 60

    private enum Key {
        static let name = OuDiaKey(
            name: "Rosenmei",
            coding: .escapedText,
            presence: .required
        )
        static let diagramStartTime = OuDiaKey(
            name: "KitenJikoku",
            coding: .time,
            presence: .optional(defaultValue: .midnight)
        )
        static let defaultDiagramStationSpacing = OuDiaKey(
            name: "DiagramDgrYZahyouKyoriDefault",
            coding: .integer,
            presence: .alwaysWrittenByOuDia(defaultValue: ouDiaDefaultDiagramStationSpacing)
        )
        static let comment = OuDiaKey(
            name: "Comment",
            coding: .escapedText,
            presence: .optional(defaultValue: "")
        )
    }
}
