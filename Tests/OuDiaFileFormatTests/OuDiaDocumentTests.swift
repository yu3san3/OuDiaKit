import Foundation
import Testing

struct OuDiaDocumentTests {
    static func fixtureData(named name: String) throws -> Data {
        let url = try #require(
            Bundle.module.url(
                forResource: name,
                withExtension: "oud",
                subdirectory: "Fixtures"
            )
        )
        return try Data(contentsOf: url)
    }

    static func fixtureText(
        replacing original: String,
        with replacement: String
    ) throws -> String {
        let text = try text(of: fixtureData(named: "quirks"))
        try #require(text.contains(original))

        return text.replacingOccurrences(
            of: original,
            with: replacement
        )
    }

    static func text(of data: Data) throws -> String {
        try #require(String(data: data, encoding: .shiftJIS))
    }
}
