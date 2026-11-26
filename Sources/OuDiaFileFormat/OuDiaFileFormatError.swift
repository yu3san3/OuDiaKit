import Foundation
import OuDiaTree

public enum OuDiaFileFormatError: Error, Equatable, Sendable {
    case notShiftJISText
    case malformedTree(OuDiaTreeParseError)
    case missingBlock(name: String)
    case missingKey(key: String, blockName: String)
    case invalidValue(key: String, value: String)
    case trainTypeIndexOutOfRange(index: Int)
    case tooManyStationTimes(count: Int, stationCount: Int)
    case unencodableCharacters(Set<Character>)
}

extension OuDiaFileFormatError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .notShiftJISText:
            "The file is not a Shift_JIS text."
        case let .malformedTree(error):
            "The file has an invalid structure: \(error)"
        case let .missingBlock(name):
            "The file has no \(name) block."
        case let .missingKey(key, blockName):
            "The \(blockName) block has no \(key) value."
        case let .invalidValue(key, value):
            "The value \"\(value)\" of \(key) is invalid."
        case let .trainTypeIndexOutOfRange(index):
            "A train refers to the train type \(index), which does not exist."
        case let .tooManyStationTimes(count, stationCount):
            "A train has \(count) station times for \(stationCount) stations."
        case let .unencodableCharacters(characters):
            "These characters cannot be saved in Shift_JIS: \(String(characters.sorted()))"
        }
    }
}
