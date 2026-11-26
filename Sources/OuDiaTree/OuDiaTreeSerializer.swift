import Foundation

public struct OuDiaTreeSerializer: Sendable {
    public init() {}

    public func serialize(_ tree: OuDiaTree) -> Data {
        let separator = Array(tree.lineSeparator.rawValue.utf8)
        var bytes = Array(lines(of: tree.root).joined(separator: separator))
        if tree.endsWithLineSeparator {
            bytes += separator
        }
        return .init(bytes)
    }

    private func lines(of node: OuDiaNode) -> [[UInt8]] {
        node.entries.flatMap { entry -> [[UInt8]] in
            switch entry {
            case let .property(key, value):
                [Array(key.utf8) + [OuDiaSyntax.equalSign] + value]
            case let .block(name, childNode):
                [Array(name.utf8) + [OuDiaSyntax.period]] + lines(of: childNode) + [[OuDiaSyntax.period]]
            case .blankLine:
                [[]]
            }
        }
    }
}
