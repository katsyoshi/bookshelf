# bookshelf

レーザーカッターで作る、接着剤を使わずに組み立てられる生活雑貨の設計集です。各作品のページに加工データ、材料、組み立て手順をまとめています。

## 作品一覧

| 作品 | 材料 | 状態 |
| --- | --- | --- |
| [卓上本立て](designs/bookstand/README.md) | 厚さ5 mmの段ボール | 試作設計・実物未検証 |
| [Corne Cherry v3 木製外枠ケース](designs/corne-cherry-v3/README.md) | シナ合板 3 mm・バー式は薄段ボール併用 | 試作設計・実物未検証 |

## 図面の生成

[Corne Cherry v3 差し込み式](designs/corne-cherry-v3/tabbed/README.md) の溝幅はRubyで変更できます。追加のgemは不要です。リポジトリのルートから次のコマンドで標準の図面を再生成できます。

```sh
ruby designs/corne-cherry-v3/tabbed/generate.rb
```

## ライセンス

| 対象 | ライセンス |
| --- | --- |
| リポジトリ全体の独自ソースコード（図面生成スクリプトを含む） | [MIT](LICENSE_MIT) |
| 独自の設計データ（生成したSVG・DXFを含む）、図解、説明書 | [CC BY 4.0](LICENSE_CC) |

設計データや説明書を共有するときのクレジット例は「[bookshelf](https://github.com/katsyoshi/bookshelf) by katsyoshi · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.ja)」です。変更を加えた場合はその旨も記載してください。

第三者の著作物には各権利者の条件が適用されます。[crkbdの権利表示](designs/corne-cherry-v3/THIRD_PARTY_NOTICES.md)を参照してください。
