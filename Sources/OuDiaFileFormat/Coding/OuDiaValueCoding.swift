import Foundation

struct OuDiaValueCoding<Value: Equatable & Sendable>: Sendable {
    let decode: @Sendable ([UInt8]) -> Value?
    let encode: @Sendable (Value) throws(OuDiaFileFormatError) -> [UInt8]

    private static func asciiText(of bytes: [UInt8]) -> String? {
        let isASCII = bytes.allSatisfy { $0 < 0x80 }
        guard isASCII else { return nil }

        return String(
            decoding: bytes,
            as: UTF8.self
        )
    }
}

extension OuDiaValueCoding where Value == String {
    static var plainText: OuDiaValueCoding {
        .init(
            decode: { OuDiaTextEncoding.string(from: $0) },
            encode: { text throws(OuDiaFileFormatError) in try OuDiaTextEncoding.bytes(from: text) }
        )
    }

    /// 路線名・駅名・備考などの文字列。`十` のように 2 バイト目が `0x5C` の文字の `0x5C` も重ねる。CR と CRLF は LF に揃えて書く。
    static var escapedText: OuDiaValueCoding {
        .init(
            decode: { bytes in
                OuDiaTextEncoding.string(from: ByteEscaping.unescape(bytes))
            },
            encode: { text throws(OuDiaFileFormatError) in
                let lineFeedText = text
                    .replacingOccurrences(of: "\r\n", with: "\n")
                    .replacingOccurrences(of: "\r", with: "\n")
                let bytes = try OuDiaTextEncoding.bytes(from: lineFeedText)
                return ByteEscaping.escape(bytes)
            }
        )
    }
}

extension OuDiaValueCoding where Value == Bool {
    static var bool: OuDiaValueCoding {
        .init(
            decode: { bytes -> Bool? in
                let text = asciiText(of: bytes)
                return switch text {
                case "1": true
                case "0": false
                default: nil
                }
            },
            encode: { Array(($0 ? "1" : "0").utf8) }
        )
    }
}

extension OuDiaValueCoding where Value == Int {
    static var integer: OuDiaValueCoding {
        .init(
            decode: { asciiText(of: $0).flatMap { Int($0) } },
            encode: { Array(String($0).utf8) }
        )
    }
}

extension OuDiaValueCoding where Value == OuDiaTime {
    static var time: OuDiaValueCoding {
        .init(
            decode: { asciiText(of: $0).flatMap(OuDiaTime.init(ouDiaText:)) },
            encode: { Array($0.ouDiaText.utf8) }
        )
    }
}

extension OuDiaValueCoding where Value == OuDiaColor {
    static var color: OuDiaValueCoding {
        .init(
            decode: { bytes in
                let text = asciiText(of: bytes)
                let value = text.flatMap {
                    UInt32(
                        $0,
                        radix: 16
                    )
                }
                let hasEightDigits = text?.count == 8
                guard
                    hasEightDigits,
                    let value
                else { return nil }

                return .init(
                    red: UInt8(value & 0xFF),
                    green: UInt8((value >> 8) & 0xFF),
                    blue: UInt8((value >> 16) & 0xFF)
                )
            },
            encode: { color in
                let text = String(
                    format: "00%02X%02X%02X",
                    color.blue,
                    color.green,
                    color.red
                )
                return Array(text.utf8)
            }
        )
    }
}

extension OuDiaValueCoding where Value: RawRepresentable<String> {
    static var rawValue: OuDiaValueCoding {
        .init(
            decode: { asciiText(of: $0).flatMap(Value.init) },
            encode: { Array($0.rawValue.utf8) }
        )
    }
}

private enum ByteEscaping {
    private static let backslash: UInt8 = 0x5C
    private static let lineFeed: UInt8 = 0x0A
    private static let letterN: UInt8 = 0x6E

    static func unescape(_ bytes: [UInt8]) -> [UInt8] {
        var result: [UInt8] = []
        var index = bytes.startIndex
        while index < bytes.endIndex {
            let byte = bytes[index]
            let nextIndex = bytes.index(after: index)
            let isEscapeSequence = byte == backslash && nextIndex < bytes.endIndex
            guard isEscapeSequence else {
                result.append(byte)
                index = nextIndex
                continue
            }

            switch bytes[nextIndex] {
            case backslash: result.append(backslash)
            case letterN: result.append(lineFeed)
            default: result += [byte, bytes[nextIndex]]
            }
            index = bytes.index(after: nextIndex)
        }
        return result
    }

    static func escape(_ bytes: [UInt8]) -> [UInt8] {
        bytes.flatMap { byte -> [UInt8] in
            switch byte {
            case backslash: [backslash, backslash]
            case lineFeed: [backslash, letterN]
            default: [byte]
            }
        }
    }
}
