import OuDiaTree
import Testing

struct OuDiaNodeTests {
    @Test("ブロックを置き換えた場合、新しいブロックが元の最初のブロックの位置に並び、ほかの行の位置は変わらない")
    func replaceBlocks() {
        var node = OuDiaNode(entries: [
            Self.property("Rosenmei", "A"),
            .block(name: "Eki", node: .init(entries: [Self.property("Ekimei", "A")])),
            Self.property("Unknown", "1"),
            .block(name: "Eki", node: .init(entries: [Self.property("Ekimei", "B")])),
            .block(name: "Dia", node: .init()),
        ])
        let newStation = OuDiaNode(entries: [Self.property("Ekimei", "C")])
        let expectedEntries: [OuDiaNode.Entry] = [
            Self.property("Rosenmei", "A"),
            .block(name: "Eki", node: newStation),
            Self.property("Unknown", "1"),
            .block(name: "Dia", node: .init()),
        ]

        node.replaceBlocks(
            named: "Eki",
            with: [newStation]
        )

        #expect(node.entries == expectedEntries)
    }

    @Test("置き換え先のブロックが元に無い場合、新しいブロックが指定したブロックの前に入る")
    func replaceMissingBlocks() {
        var node = OuDiaNode(entries: [
            Self.property("Rosenmei", "A"),
            .block(name: "Ressyasyubetsu", node: .init()),
            Self.property("KitenJikoku", "400"),
        ])
        let station = OuDiaNode(entries: [Self.property("Ekimei", "A")])
        let expectedEntries: [OuDiaNode.Entry] = [
            Self.property("Rosenmei", "A"),
            .block(name: "Eki", node: station),
            .block(name: "Ressyasyubetsu", node: .init()),
            Self.property("KitenJikoku", "400"),
        ]

        node.replaceBlocks(
            named: "Eki",
            with: [station],
            insertingBefore: ["Ressyasyubetsu"]
        )

        #expect(node.entries == expectedEntries)
    }

    private static func property(
        _ key: String,
        _ value: String
    ) -> OuDiaNode.Entry {
        .property(
            key: key,
            value: Array(value.utf8)
        )
    }
}
