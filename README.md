# `OuDiaKit`

OuDia 形式の `.oud` ファイルを、値を失わずに読み書きする Swift パッケージです。

## 使い方

```swift
import OuDiaFileFormat

var document = try OuDiaDocument(data: data)
document.route.stations[0].name = "新駅名"
let outputData = try document.data()
```

書き出すと、変えた値の行だけが変わります。型にしていないキー・行の並び・改行コードは、読み込んだときのまま残ります。そのため、何も変えずに書き出すと、読み込んだバイト列と一致します。

## 型にしていないブロックを扱う

`DispProp` など、型にしていないブロックは、キーと値の木構造を直接書き換えて扱います。

```swift
import OuDiaTree

var tree = try document.tree()
var dispProp = tree.root.blocks(named: "DispProp")[0]
dispProp.setValue(Array("000000FF".utf8), forKey: "DiaMojiColor")
tree.root.replaceBlocks(named: "DispProp", with: [dispProp])
document = try OuDiaDocument(tree: tree)
```

木構造は、値を Shift_JIS のバイト列のまま持ちます。
