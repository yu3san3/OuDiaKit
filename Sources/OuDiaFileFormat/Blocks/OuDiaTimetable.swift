import OuDiaTree

/// `Dia` ブロック
public struct OuDiaTimetable: Equatable, Sendable {
    static let blockName = "Dia"

    public var name: String
    /// `Kudari` ブロックの列車。書き出すと、`downTrains` の列車の `Houkou` を `Kudari` にする。
    public var downTrains: [OuDiaTrain]
    /// `Nobori` ブロックの列車。書き出すと、`upTrains` の列車の `Houkou` を `Nobori` にする。
    public var upTrains: [OuDiaTrain]

    private let sourceNode: OuDiaNode?

    var allTrains: [OuDiaTrain] {
        downTrains + upTrains
    }

    public init(
        name: String,
        downTrains: [OuDiaTrain] = [],
        upTrains: [OuDiaTrain] = []
    ) {
        self.name = name
        self.downTrains = downTrains
        self.upTrains = upTrains
        sourceNode = nil
    }

    init(node: OuDiaNode) throws(OuDiaFileFormatError) {
        name = try node.value(
            for: Key.name,
            blockName: Self.blockName
        )
        downTrains = try Self.readTrains(
            in: node,
            direction: .down
        )
        upTrains = try Self.readTrains(
            in: node,
            direction: .up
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

        for direction in OuDiaTrainDirection.allCases {
            let trains =
                switch direction {
                case .down: downTrains
                case .up: upTrains
                }
            let sourceTrainListNode = node.blocks(named: direction.rawValue).first
            let isTrainListOmitted =
                origin == .loaded
                && sourceTrainListNode == nil
                && trains.isEmpty
            guard !isTrainListOmitted else { continue }

            var trainNodes: [OuDiaNode] = []
            for train in trains {
                trainNodes.append(try train.node(listDirection: direction))
            }
            var trainListNode = sourceTrainListNode ?? .init()
            trainListNode.replaceBlocks(
                named: OuDiaTrain.blockName,
                with: trainNodes
            )
            node.replaceBlocks(
                named: direction.rawValue,
                with: [trainListNode],
                insertingBefore: direction == .down ? [OuDiaTrainDirection.up.rawValue] : []
            )
        }
        return node
    }

    private static func readTrains(
        in node: OuDiaNode,
        direction: OuDiaTrainDirection
    ) throws(OuDiaFileFormatError) -> [OuDiaTrain] {
        let trainListNode = node.blocks(named: direction.rawValue).first
        var trains: [OuDiaTrain] = []
        for trainNode in trainListNode?.blocks(named: OuDiaTrain.blockName) ?? [] {
            trains.append(
                try .init(
                    node: trainNode,
                    listDirection: direction
                )
            )
        }
        return trains
    }
}

extension OuDiaTimetable {
    private enum Key {
        static let name = OuDiaKey(
            name: "DiaName",
            coding: .escapedText,
            presence: .required
        )
    }
}
