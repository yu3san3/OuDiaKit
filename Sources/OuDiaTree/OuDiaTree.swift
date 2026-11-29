/// `.oud` のファイル全体。バイト列へ戻したときに元と一致する。
public struct OuDiaTree: Equatable, Sendable {
    public var root: OuDiaNode
    public var lineSeparator: LineSeparator
    public var endsWithLineSeparator: Bool

    public init(
        root: OuDiaNode,
        lineSeparator: LineSeparator = .crlf,
        endsWithLineSeparator: Bool = true
    ) {
        self.root = root
        self.lineSeparator = lineSeparator
        self.endsWithLineSeparator = endsWithLineSeparator
    }
}

extension OuDiaTree {
    public enum LineSeparator: String, Sendable {
        case crlf = "\r\n"
        case lf = "\n"
    }
}
