# 米国の先物の建玉（CFTC）

米国の商品先物取引委員会（CFTC）が公表する [Commitments of Traders](https://publicreporting.cftc.gov/) を、取引者の区分ごとに 1 行のテーブルにしたデータセットです。

| テーブル | 内容 | 期間 |
| --- | --- | --- |
| `commitments_of_traders.legacy_positions` | 全銘柄。投機筋・実需筋・小口の 3 区分 | 1986 年 1 月〜 |
| `commitments_of_traders.financial_positions` | 通貨・金利・株価指数・暗号資産。ヘッジファンドなど 5 区分 | 2006 年 6 月〜 |
| `commitments_of_traders.disaggregated_positions` | 農産物・エネルギー・金属など。資産運用業者など 5 区分 | 2006 年 6 月〜 |
| `commitments_of_traders.index_trader_positions` | 農産物 13 銘柄。商品指数に連動する運用を分けた 4 区分 | 2006 年 1 月〜 |
| `commitments_of_traders.open_interest` | 建玉の合計、取引者の数、上位 4 者・8 者の割合 | 1986 年 1 月〜 |
| `commitments_of_traders.contracts` | 銘柄の一覧 | |

オプションを含む値は、`legacy_positions` と `open_interest` では 1995 年 3 月からです。

## 使い方

円の先物で、投機筋がどれだけ買い越し・売り越しか:

```sql
SELECT report_date, long_contracts, short_contracts, net_contracts
FROM cftc.commitments_of_traders.legacy_positions
WHERE contract_code = '097741'  -- JAPANESE YEN
  AND instruments = 'futures_only'
  AND trader_category = 'noncommercial'
ORDER BY report_date DESC;
```

銘柄コードは `contracts` で探します。

```sql
SELECT contract_code, contract_name, exchange_code, last_report_date
FROM cftc.commitments_of_traders.contracts
WHERE contract_name ILIKE '%nikkei%';
```

## 読むときの注意

- `instruments` は必ず 1 つに絞ります。`futures_and_options` は `futures_only` の枚数を含みます
- `report_date` は持ち高の基準日で、公表は数日後です。売買の検証では、その時点で公表済みの行だけを使えるように `published_at` で絞ります。`published_at` は CFTC の API に行が載った日時で、基準日が 2022 年 9 月 13 日より前の行は空です。CFTC のウェブサイトへの掲載とは時刻が違うことがあります
- 2025 年秋の米国政府の閉鎖のように、公表が何週間も遅れた時期があります
- 2026 年 12 月 14 日の基準日から、週 1 回の公表が週 2 回になりました。前回差（`*_change`）の間隔も、それまでの 1 週間から 2〜5 日に変わります
- `S&P 500 Consolidated` などの銘柄は、通常の先物とミニなどを 1 つにまとめた値です。個別の銘柄と足すと二重になります
- 取引者の数が空の区分は、4 人未満のため CFTC が公表していないものです（`financial_positions` と `disaggregated_positions`）

農産物の報告にある旧穀・新穀の内訳は収録していません。

## 出典と利用条件

- 出典: U.S. Commodity Futures Trading Commission, Commitments of Traders
- CFTC のウェブサイトの政府情報はパブリックドメインです（[CFTC Web Policy](https://www.cftc.gov/WebPolicy/index.htm)）。CFTC は、再利用するときに出典を示すよう求めています
- 枚数は CFTC が公表した値です。`net_contracts` は買いから売りを引いて計算しています。日本語の題名と説明は CFTC の公式の翻訳ではありません

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
