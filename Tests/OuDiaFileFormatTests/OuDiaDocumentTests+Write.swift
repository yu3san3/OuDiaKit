import Foundation
import OuDiaFileFormat
import Testing

extension OuDiaDocumentTests {
    struct WriteTests {
        @Test(
            "1 駅の時刻を変えた場合、書き出したデータはその駅の EkiJikoku の行だけが変わり、運行しない駅の 0 や末尾のカンマなどほかのバイトは元のまま残る",
            arguments: [
                (
                    1,
                    OuDiaStationTime(
                        handling: .stop,
                        arrival: OuDiaTime(
                            hour: 7,
                            minute: 6
                        )
                    ),
                    "EkiJikoku=0,1;706/,\r\n"
                ),
                (
                    2,
                    OuDiaStationTime(
                        handling: .stop,
                        arrival: OuDiaTime(
                            hour: 7,
                            minute: 10
                        )
                    ),
                    "EkiJikoku=0,1;705/,1;710/\r\n"
                ),
                (
                    2,
                    OuDiaStationTime(
                        handling: .stop,
                        departure: OuDiaTime(
                            hour: 7,
                            minute: 10
                        )
                    ),
                    "EkiJikoku=0,1;705/,1;710\r\n"
                ),
                (
                    2,
                    OuDiaStationTime(handling: .pass),
                    "EkiJikoku=0,1;705/,2\r\n"
                ),
            ] as [(Int, OuDiaStationTime, String)]
        )
        func writeEditedStationTime(
            stationIndex: Int,
            stationTime: OuDiaStationTime,
            expectedLine: String
        ) throws {
            var document = try OuDiaDocument(data: OuDiaDocumentTests.fixtureData(named: "quirks"))
            document.route.timetables[0].downTrains[1].stationTimes[stationIndex] = stationTime
            let expectedText = try OuDiaDocumentTests.fixtureText(
                replacing: "EkiJikoku=0,1;705/,\r\n",
                with: expectedLine
            )

            let writtenText = try OuDiaDocumentTests.text(of: document.data())

            #expect(writtenText == expectedText)
        }

        @Test("既定の駅間幅を変えた場合、書き出したデータはその行だけが変わる")
        func writeEditedDefaultDiagramStationSpacing() throws {
            let data = try OuDiaDocumentTests.fixtureData(named: "version101")
            var document = try OuDiaDocument(data: data)
            document.route.defaultDiagramStationSpacing = 300
            let expectedText = try OuDiaDocumentTests.text(of: data).replacingOccurrences(
                of: "DiagramDgrYZahyouKyoriDefault=60\r\n",
                with: "DiagramDgrYZahyouKyoriDefault=300\r\n"
            )

            let writtenText = try OuDiaDocumentTests.text(of: document.data())

            #expect(writtenText == expectedText)
        }

        @Test("駅と列車を新しく足した場合、書き出したデータには OuDia が常に書くキーが既定値でも入り、上り列車の Houkou は Nobori になる")
        func writeNewBlocks() throws {
            var document = try OuDiaDocument(data: OuDiaDocumentTests.fixtureData(named: "quirks"))
            document.route.stations.append(.init(name: "新駅"))
            document.route.timetables[0].upTrains.append(.init(trainTypeIndex: 0))

            let writtenText = try OuDiaDocumentTests.text(of: document.data())

            let hasNewStation = writtenText.contains(
                "Eki.\r\nEkimei=新駅\r\nEkijikokukeisiki=Jikokukeisiki_Hatsu\r\nEkikibo=Ekikibo_Ippan\r\n.\r\n"
            )
            let hasNewUpTrain = writtenText.contains(
                "Ressya.\r\nHoukou=Nobori\r\nSyubetsu=0\r\nEkiJikoku=\r\n.\r\n"
            )
            #expect(hasNewStation)
            #expect(hasNewUpTrain)
        }

        @Test("種別の色の R・G・B が別々の値の場合、書き出した行が 00BBGGRR の形になり、読み込み直すと同じ色になる")
        func writeTrainTypeColor() throws {
            let textColor = OuDiaColor(
                red: 0x11,
                green: 0x22,
                blue: 0x33
            )
            let lineColor = OuDiaColor(
                red: 0x44,
                green: 0x55,
                blue: 0x66
            )
            var document = try OuDiaDocument(data: OuDiaDocumentTests.fixtureData(named: "quirks"))
            document.route.trainTypes.append(
                .init(
                    name: "色",
                    timetableTextColor: textColor,
                    diagramLineColor: lineColor
                )
            )

            let writtenText = try OuDiaDocumentTests.text(of: document.data())

            let hasTextColorLine = writtenText.contains("JikokuhyouMojiColor=00332211\r\n")
            let hasLineColorLine = writtenText.contains("DiagramSenColor=00665544\r\n")
            let reloadedTrainType = try #require(OuDiaDocument(text: writtenText).route.trainTypes.last)
            #expect(hasTextColorLine)
            #expect(hasLineColorLine)
            #expect(reloadedTrainType.timetableTextColor == textColor)
            #expect(reloadedTrainType.diagramLineColor == lineColor)
        }

        @Test("2 バイト目が 0x5C の文字を読み書きした場合、読み込んだ名前では重ねた 0x5C が 1 つになり、書き出したデータでは 0x5C が重なる")
        func escapeBackslashBytes() throws {
            let text = try OuDiaDocumentTests.fixtureText(
                replacing: "Ekimei=中間",
                with: "Ekimei=十\\村"
            )
            var document = try OuDiaDocument(text: text)
            let readName = document.route.stations[1].name
            document.route.stations[1].name = "表示"
            let expectedText = try OuDiaDocumentTests.fixtureText(
                replacing: "Ekimei=中間",
                with: "Ekimei=表\\示"
            )

            let writtenText = try OuDiaDocumentTests.text(of: document.data())

            #expect(readName == "十村")
            #expect(writtenText == expectedText)
        }

        @Test(
            "名前に改行を含めた場合、改行の種類によらず、書き出したデータでは改行が 0x5C 0x6E になる",
            arguments: [
                "a\nb",
                "a\r\nb",
                "a\rb",
            ]
        )
        func escapeLineBreak(name: String) throws {
            var document = try OuDiaDocument(data: OuDiaDocumentTests.fixtureData(named: "quirks"))
            document.route.stations[1].name = name
            let expectedText = try OuDiaDocumentTests.fixtureText(
                replacing: "Ekimei=中間",
                with: "Ekimei=a\\nb"
            )

            let writtenText = try OuDiaDocumentTests.text(of: document.data())

            #expect(writtenText == expectedText)
        }
    }
}
