import Foundation
import OuDiaTree
import Testing

struct OuDiaTreeParserTests {
    @Test(
        "バイト列を木構造に変換してバイト列へ戻した場合、戻したバイト列が元と一致する",
        arguments: [
            "FileType=OuDia.1.02\r\nRosen.\r\nRosenmei=線\r\n.\r\n",
            "FileType=OuDia.1.02\r\nRosen.\r\n-=-\r\nComment=a=b\r\n.\r\n\r\n",
            "FileType=OuDia.1.02\nFileType=X\nRosen.\n.",
            "FileType=OuDia.1.02\r\nComment=a\nb\r\n",
            "",
        ]
    )
    func roundTrip(text: String) throws {
        let data = Data(text.utf8)
        let tree = try OuDiaTreeParser().parse(data)

        let result = OuDiaTreeSerializer().serialize(tree)

        #expect(result == data)
    }

    @Test("値に = を含む行の場合、読み込んだ値が最初の = より後ろのバイト列になる")
    func propertyWithEqualSign() throws {
        let tree = try OuDiaTreeParser().parse(Data("Comment=a=b\r\n".utf8))
        let expectedValue = Array("a=b".utf8)

        let value = tree.root.value(forKey: "Comment")

        #expect(value == expectedValue)
    }

    @Test(
        "ブロックの開始と終了が対応しない場合、読み込みが対応しない箇所を示すエラーで失敗する",
        arguments: [
            ("Rosen.\r\nRosenmei=A\r\n", OuDiaTreeParseError.unclosedBlock(name: "Rosen")),
            ("Rosenmei=A\r\n.\r\n", OuDiaTreeParseError.unexpectedBlockEnd(lineNumber: 2)),
        ]
    )
    func unbalancedBlocks(
        text: String,
        expectedError: OuDiaTreeParseError
    ) {
        #expect(throws: expectedError) {
            try OuDiaTreeParser().parse(Data(text.utf8))
        }
    }
}
