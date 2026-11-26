import Foundation
import OuDiaFileFormat
import Testing

extension OuDiaDocumentTests {
    struct RoundTripTests {
        @Test(
            "編集せずに書き出した場合、書き出したデータが元のファイルとバイト単位で一致する",
            arguments: [
                "quirks",
                "version101",
            ]
        )
        func roundTripFixture(name: String) throws {
            let data = try OuDiaDocumentTests.fixtureData(named: name)
            let document = try OuDiaDocument(data: data)

            let writtenData = try document.data()

            #expect(writtenData == data)
        }

        @Test(
            "OuDia がまれに書く形を含むファイルを編集せずに書き出した場合、書き出したデータが元のファイルとバイト単位で一致する",
            arguments: [
                ("EkiJikoku=1;800,1;805/806,1;815/", "EkiJikoku=1;800,1;805/806,1;815/,"),
                (
                    "Nobori.\r\nRessya.\r\nHoukou=Nobori\r\nSyubetsu=0\r\nRessyabangou=102\r\nEkiJikoku=1;800,1;805/806,1;815/\r\n.\r\n.\r\n",
                    ""
                ),
                (
                    "Nobori.\r\nRessya.\r\n",
                    "Nobori.\r\nRessya.\r\n.\r\nRessya.\r\n"
                ),
            ]
        )
        func roundTripVariant(
            original: String,
            replacement: String
        ) throws {
            let text = try OuDiaDocumentTests.fixtureText(
                replacing: original,
                with: replacement
            )
            let data = try #require(text.data(using: .shiftJIS))
            let document = try OuDiaDocument(data: data)

            let writtenData = try document.data()

            #expect(writtenData == data)
        }

        @Test(
            "同じ文字に別の符号がある文字を含むファイルを読み込んだ場合、読み込んだ名前が元の文字になり、編集せずに書き出したデータが元のファイルと一致する",
            arguments: [
                ([0xFB, 0xFC, 0xFA, 0xB1, 0xFA, 0x5C, 0x5C], "髙﨑纊"),
                ([0xEE, 0xE0, 0xED, 0x95, 0xED, 0x40, 0x6E], "髙﨑纊n"),
            ] as [([UInt8], String)]
        )
        func roundTripDuplicateCodeCharacters(
            nameBytes: [UInt8],
            expectedName: String
        ) throws {
            let data = try OuDiaDocumentTests.fixtureData(named: "quirks")
            let stationNameBytes = try #require("Ekimei=中間".data(using: .shiftJIS))
            let stationNameRange = try #require(data.range(of: stationNameBytes))
            var duplicateCodeData = data
            duplicateCodeData.replaceSubrange(
                stationNameRange,
                with: Data("Ekimei=".utf8) + Data(nameBytes)
            )
            let document = try OuDiaDocument(data: duplicateCodeData)

            let writtenData = try document.data()

            #expect(document.route.stations[1].name == expectedName)
            #expect(writtenData == duplicateCodeData)
        }

        @Test(
            "手元の実在するファイルを編集せずに書き出した場合、書き出したデータが元のファイルとバイト単位で一致する",
            .enabled(if: ProcessInfo.processInfo.environment["OUDIA_SAMPLE_DIRECTORY"] != nil)
        )
        func roundTripLocalFiles() throws {
            let directoryPath = try #require(
                ProcessInfo.processInfo.environment["OUDIA_SAMPLE_DIRECTORY"]
            )
            let enumerator = FileManager.default.enumerator(atPath: directoryPath)
            let paths = (enumerator?.allObjects as? [String] ?? []).filter { $0.hasSuffix(".oud") }
            try #require(!paths.isEmpty)

            for path in paths {
                let url = URL(fileURLWithPath: directoryPath).appendingPathComponent(path)
                let data = try Data(contentsOf: url)
                let document = try OuDiaDocument(data: data)

                let writtenData = try document.data()

                #expect(
                    writtenData == data,
                    "\(path)"
                )
            }
        }
    }
}
