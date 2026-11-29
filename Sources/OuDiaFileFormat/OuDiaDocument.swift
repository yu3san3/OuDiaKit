import Foundation
import OuDiaTree

/// `.oud` のファイル全体。
///
/// 書き出すと、`route` で変えた値だけを書き換え、ほかの値・型にしていないキー・行の並びは読み込んだときのバイト列のまま残す。
public struct OuDiaDocument: Equatable, Sendable {
    public var route: OuDiaRoute

    private let sourceTree: OuDiaTree

    public init(data: Data) throws(OuDiaFileFormatError) {
        let isShiftJISText = OuDiaTextEncoding.string(from: Array(data)) != nil
        guard isShiftJISText else { throw .notShiftJISText }

        let tree: OuDiaTree
        do {
            tree = try OuDiaTreeParser().parse(data)
        } catch {
            throw .malformedTree(error)
        }

        try self.init(tree: tree)
    }

    public init(text: String) throws(OuDiaFileFormatError) {
        let bytes = try OuDiaTextEncoding.bytes(from: text)
        try self.init(data: .init(bytes))
    }

    /// `DispProp` など、型にしていないブロックを書き換えるときは、`tree()` で得た木構造を書き換えてから `init(tree:)` で読み込み直す。
    public init(tree: OuDiaTree) throws(OuDiaFileFormatError) {
        let routeNode = tree.root.blocks(named: OuDiaRoute.blockName).first
        guard let routeNode else { throw .missingBlock(name: OuDiaRoute.blockName) }

        route = try .init(node: routeNode)
        sourceTree = tree
    }

    public func tree() throws(OuDiaFileFormatError) -> OuDiaTree {
        var tree = sourceTree
        tree.root.replaceBlocks(
            named: OuDiaRoute.blockName,
            with: [try route.node()]
        )
        return tree
    }

    public func data() throws(OuDiaFileFormatError) -> Data {
        let tree = try tree()
        return OuDiaTreeSerializer().serialize(tree)
    }
}
