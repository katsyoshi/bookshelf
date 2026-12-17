# bookshelf

レーザーカッターで作る、接着剤を使わずに組み立てられる生活雑貨の設計集です。各作品のページに加工データ、材料、組み立て手順をまとめています。

## 作品一覧

| 完成イメージ | 作品 | 材料と組み方 |
| --- | --- | --- |
| <img src="designs/bookstand/assembled.svg" width="145" alt="卓上本立て"> | [卓上本立て](designs/bookstand/README.md) | 5 mm段ボールの4枚を差し込む |
| <img src="designs/corne-cherry-v3/layered/assembled.svg" width="190" alt="Corneの外枠"> | [Corne Cherry v3 木製外枠](designs/corne-cherry-v3/README.md) | 3 mmシナ合板。積層式・差し込み式・段ボール支柱のバー式から選ぶ |

いずれも実物未検証の試作設計です。完成図と分解図は説明用です。加工には各作品の表からSVGかDXFを1種類選び、mm単位・等倍で読み込んでください。

## 用意するもの

レーザーカッター、対応する材料、厚みを測るノギス、試し切り用の端材。CorneにはM2ネジ用のドライバーも使います。施設が許可した材料を使い、排気しながら加工を見守り、終了後も段ボール内部に火種がないか確認してください。

## 図面の生成

[Corne Cherry v3 差し込み式](designs/corne-cherry-v3/tabbed/README.md) の溝幅はRubyで変更できます。追加のgemは不要です。リポジトリのルートから次のコマンドで標準の図面を再生成できます。

```sh
ruby designs/corne-cherry-v3/tabbed/generate.rb
```

加工図面を変更したら、ルートで `ruby designs/illustrate.rb` を実行すると、本立てとCorneの完成図、Corneの分解図を更新できます。Ruby 3.3で確認済みです。板厚・部品順・投影方向はスクリプト内の設定です。構造を変えた場合は設定も見直してください。

## ライセンス

| 対象 | ライセンス |
| --- | --- |
| リポジトリ全体の独自ソースコード（図面生成スクリプトを含む） | [MIT](LICENSE_MIT) |
| 独自の設計データ（生成したSVG・DXFを含む）、図解、説明書 | [CC BY 4.0](LICENSE_CC) |

設計データや説明書を共有するときのクレジット例は「[bookshelf](https://github.com/katsyoshi/bookshelf) by katsyoshi · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.ja)」です。変更を加えた場合はその旨も記載してください。

第三者の著作物には各権利者の条件が適用されます。[crkbdの権利表示](designs/corne-cherry-v3/THIRD_PARTY_NOTICES.md)を参照してください。
