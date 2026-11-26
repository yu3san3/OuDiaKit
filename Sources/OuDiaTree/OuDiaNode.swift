/// `.oud` の 1 つのブロックの中身。行を出てきた順に持ち、キーの意味は扱わない。
///
/// 値は、文字コードの変換もエスケープの解除もしていない、ファイルのバイト列のまま持つ。
public struct OuDiaNode: Equatable, Sendable {
    public var entries: [Entry]

    public init(entries: [Entry] = []) {
        self.entries = entries
    }

    public var blocks: [(name: String, node: OuDiaNode)] {
        entries.compactMap { entry in
            guard case let .block(name, node) = entry else { return nil }

            return (name, node)
        }
    }

    /// 同じキーが複数あるときは、最初の値を返す。
    public func value(forKey key: String) -> [UInt8]? {
        entries.lazy.compactMap { entry in
            guard
                case let .property(entryKey, value) = entry,
                entryKey == key
            else { return nil }

            return value
        }
        .first
    }

    public func blocks(named name: String) -> [OuDiaNode] {
        blocks.filter { $0.name == name }.map(\.node)
    }

    /// 同じキーが複数あるときは、最初の値だけを書き換える。キーが無ければ、最初のブロックの前に足す。
    public mutating func setValue(
        _ value: [UInt8],
        forKey key: String
    ) {
        let index = entries.firstIndex { entry in
            guard case let .property(entryKey, _) = entry else { return false }

            return entryKey == key
        }
        if let index {
            entries[index] = .property(
                key: key,
                value: value
            )
            return
        }

        let firstBlockIndex = entries.firstIndex { entry in
            guard case .block = entry else { return false }

            return true
        }
        entries.insert(
            .property(
                key: key,
                value: value
            ),
            at: firstBlockIndex ?? entries.endIndex
        )
    }

    /// 置き換え先の位置は、次の順に決める。
    ///
    /// - 元の `name` のブロックのうち最初のものの位置
    /// - 元に無ければ、`followingBlockNames` のブロックのうち最初のものの前
    /// - どちらも無ければ、最後のブロックの後
    public mutating func replaceBlocks(
        named name: String,
        with nodes: [OuDiaNode],
        insertingBefore followingBlockNames: Set<String> = []
    ) {
        let isTargetBlock = { (entry: Entry) -> Bool in
            guard case let .block(blockName, _) = entry else { return false }

            return blockName == name
        }
        let remainingEntries = entries.filter { !isTargetBlock($0) }
        let insertionIndex =
            entries.firstIndex(where: isTargetBlock)
            ?? Self.fallbackInsertionIndex(
                in: remainingEntries,
                before: followingBlockNames
            )
        let newEntries = nodes.map { node in
            Entry.block(
                name: name,
                node: node
            )
        }

        entries =
            Array(remainingEntries[..<insertionIndex]) + newEntries
            + remainingEntries[insertionIndex...]
    }

    private static func fallbackInsertionIndex(
        in entries: [Entry],
        before followingBlockNames: Set<String>
    ) -> Int {
        let followingBlockIndex = entries.firstIndex { entry in
            guard case let .block(blockName, _) = entry else { return false }

            return followingBlockNames.contains(blockName)
        }
        if let followingBlockIndex {
            return followingBlockIndex
        }

        let lastBlockIndex = entries.lastIndex { entry in
            guard case .block = entry else { return false }

            return true
        }
        return lastBlockIndex.map { $0 + 1 } ?? entries.endIndex
    }
}

extension OuDiaNode {
    /// キーとブロック名は ASCII の文字列
    public enum Entry: Equatable, Sendable {
        case property(key: String, value: [UInt8])
        case block(name: String, node: OuDiaNode)
        case blankLine
    }
}
