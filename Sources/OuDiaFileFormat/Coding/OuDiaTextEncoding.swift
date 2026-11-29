import Foundation

enum OuDiaTextEncoding {
    private static let encoding = String.Encoding.shiftJIS

    static func string(from bytes: [UInt8]) -> String? {
        String(
            data: Data(bytes),
            encoding: encoding
        )
    }

    static func bytes(from string: String) throws(OuDiaFileFormatError) -> [UInt8] {
        let data = string.data(using: encoding)
        guard let data else {
            let unencodableCharacters = string.filter { String($0).data(using: encoding) == nil }
            throw .unencodableCharacters(Set(unencodableCharacters))
        }

        return Array(data)
    }
}
