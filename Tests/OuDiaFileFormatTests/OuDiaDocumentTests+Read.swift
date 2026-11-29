import Foundation
import OuDiaFileFormat
import Testing

extension OuDiaDocumentTests {
    struct ReadTests {
        @Test("ファイルを読み込んだ場合、読み込んだ色・時刻・駅時刻が OuDia の形式どおりの値になる")
        func readTypedValues() throws {
            let expectedStationTimes: [OuDiaStationTime?] = [
                .init(
                    handling: .stop,
                    departure: OuDiaTime(
                        hour: 6,
                        minute: 0
                    )
                ),
                .init(handling: .pass),
                .init(
                    handling: .stop,
                    arrival: OuDiaTime(
                        hour: 6,
                        minute: 10
                    )
                ),
            ]

            let expectedStartTime = OuDiaTime(
                hour: 4,
                minute: 0
            )
            let expectedTextColor = OuDiaColor(
                red: 0xFF,
                green: 0,
                blue: 0
            )

            let route = try OuDiaDocument(data: OuDiaDocumentTests.fixtureData(named: "quirks")).route

            #expect(route.diagramStartTime == expectedStartTime)
            #expect(route.trainTypes[1].timetableTextColor == expectedTextColor)
            #expect(route.timetables[0].downTrains[0].stationTimes == expectedStationTimes)
        }

        @Test("OuDia の『列車を挿入』で足した空のブロックを読み込んだ場合、種別が 0 番で駅時刻の無い列車になる")
        func readBlankTrain() throws {
            let text = try OuDiaDocumentTests.fixtureText(
                replacing: "Nobori.\r\nRessya.\r\n",
                with: "Nobori.\r\nRessya.\r\n.\r\nRessya.\r\n"
            )
            let expectedStationTimes: [OuDiaStationTime?] = [nil]

            let route = try OuDiaDocument(text: text).route

            let blankTrain = try #require(route.timetables[0].upTrains.first)
            #expect(blankTrain.trainTypeIndex == 0)
            #expect(blankTrain.stationTimes == expectedStationTimes)
        }
    }
}
