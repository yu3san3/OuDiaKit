import Foundation

public struct OuDiaTreeParser: Sendable {
    private static let lineFeed: UInt8 = 0x0A
    private static let carriageReturn: UInt8 = 0x0D

    public init() {}

    public func parse(_ data: Data) throws(OuDiaTreeParseError) -> OuDiaTree {
        let bytes = Array(data)
        let usesCRLF = zip(bytes, bytes.dropFirst()).contains { pair in
            pair == (Self.carriageReturn, Self.lineFeed)
        }
        let lineSeparator: OuDiaTree.LineSeparator = usesCRLF ? .crlf : .lf
        var lines = Self.lines(
            of: bytes,
            separatedBy: lineSeparator
        )
        let endsWithLineSeparator = !bytes.isEmpty && lines.last == []
        if endsWithLineSeparator || bytes.isEmpty {
            lines.removeLast()
        }

        var openNodes: [(name: String, node: OuDiaNode)] = [("", .init())]
        for (index, line) in lines.enumerated() {
            let lineNumber = index + 1
            let lineKind = try Self.lineKind(
                of: line,
                lineNumber: lineNumber
            )

            switch lineKind {
            case let .entry(entry):
                openNodes[openNodes.count - 1].node.entries.append(entry)
            case let .blockStart(name):
                openNodes.append((name, .init()))
            case .blockEnd:
                let hasOpenBlock = openNodes.count > 1
                guard hasOpenBlock else { throw .unexpectedBlockEnd(lineNumber: lineNumber) }

                let closedNode = openNodes.removeLast()
                openNodes[openNodes.count - 1].node.entries.append(
                    .block(
                        name: closedNode.name,
                        node: closedNode.node
                    )
                )
            }
        }

        let unclosedBlockName = openNodes[openNodes.count - 1].name
        guard openNodes.count == 1 else { throw .unclosedBlock(name: unclosedBlockName) }

        return .init(
            root: openNodes[0].node,
            lineSeparator: lineSeparator,
            endsWithLineSeparator: endsWithLineSeparator
        )
    }

    private static func lines(
        of bytes: [UInt8],
        separatedBy lineSeparator: OuDiaTree.LineSeparator
    ) -> [[UInt8]] {
        guard lineSeparator == .crlf else {
            return bytes.split(
                separator: lineFeed,
                omittingEmptySubsequences: false
            )
            .map(Array.init)
        }

        var lines: [[UInt8]] = []
        var lineStartIndex = 0
        var index = 0
        while index < bytes.count {
            let isLineSeparator =
                bytes[index] == carriageReturn
                && index + 1 < bytes.count
                && bytes[index + 1] == lineFeed
            guard isLineSeparator else {
                index += 1
                continue
            }

            lines.append(Array(bytes[lineStartIndex..<index]))
            index += 2
            lineStartIndex = index
        }
        lines.append(Array(bytes[lineStartIndex...]))
        return lines
    }

    private static func lineKind(
        of line: [UInt8],
        lineNumber: Int
    ) throws(OuDiaTreeParseError) -> LineKind {
        if line.isEmpty {
            return .entry(.blankLine)
        }

        if let separatorIndex = line.firstIndex(of: OuDiaSyntax.equalSign) {
            let key = asciiText(of: line[..<separatorIndex])
            guard let key else { throw .unknownLine(lineNumber: lineNumber) }

            return .entry(
                .property(
                    key: key,
                    value: Array(line[line.index(after: separatorIndex)...])
                )
            )
        }

        if line == [OuDiaSyntax.period] {
            return .blockEnd
        }

        let blockName = line.last == OuDiaSyntax.period ? asciiText(of: line.dropLast()) : nil
        guard let blockName else { throw .unknownLine(lineNumber: lineNumber) }

        return .blockStart(name: blockName)
    }

    private static func asciiText(of bytes: ArraySlice<UInt8>) -> String? {
        let isASCII = bytes.allSatisfy { $0 < 0x80 }
        guard isASCII else { return nil }

        return String(
            decoding: bytes,
            as: UTF8.self
        )
    }
}

extension OuDiaTreeParser {
    private enum LineKind {
        case entry(OuDiaNode.Entry)
        case blockStart(name: String)
        case blockEnd
    }
}

public enum OuDiaTreeParseError: Error, Equatable, Sendable {
    case unexpectedBlockEnd(lineNumber: Int)
    case unknownLine(lineNumber: Int)
    case unclosedBlock(name: String)
}
