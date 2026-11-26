import Foundation
import OuDiaFileFormat
import Testing

extension OuDiaDocumentTests {
    struct ErrorTests {
        @Test(
            "不正な値を含むファイルを読み込んだ場合、読み込みが値を示すエラーで失敗する",
            arguments: [
                (
                    "Syubetsu=1\r\nRessyabangou=101", "Syubetsu=9\r\nRessyabangou=101",
                    OuDiaFileFormatError.trainTypeIndexOutOfRange(index: 9)
                ),
                (
                    "EkiJikoku=1;600,2,1;610/", "EkiJikoku=1;6x0,2,1;610/",
                    OuDiaFileFormatError.invalidValue(
                        key: "EkiJikoku",
                        value: "1;6x0"
                    )
                ),
                (
                    "EkiJikoku=1;600,2,1;610/", "EkiJikoku=1;600,2,1;610/,1;620",
                    OuDiaFileFormatError.tooManyStationTimes(
                        count: 4,
                        stationCount: 3
                    )
                ),
                (
                    "KitenJikoku=400", "KitenJikoku=5",
                    OuDiaFileFormatError.invalidValue(
                        key: "KitenJikoku",
                        value: "5"
                    )
                ),
            ]
        )
        func readInvalidValue(
            original: String,
            replacement: String,
            expectedError: OuDiaFileFormatError
        ) throws {
            let text = try OuDiaDocumentTests.fixtureText(
                replacing: original,
                with: replacement
            )

            #expect(throws: expectedError) {
                try OuDiaDocument(text: text)
            }
        }

        @Test("Shift_JIS で表せない文字を書き出す場合、書き出しがその文字を示すエラーで失敗する")
        func writeUnencodableCharacter() throws {
            var document = try OuDiaDocument(data: OuDiaDocumentTests.fixtureData(named: "quirks"))
            document.route.name = "線🚃"
            let expectedError = OuDiaFileFormatError.unencodableCharacters(["🚃"])

            #expect(throws: expectedError) {
                try document.data()
            }
        }
    }
}
