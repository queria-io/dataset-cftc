# ビルドと更新

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 更新は git -C shared pull
uv sync
scripts/build.sh   # fdl clone → python main.py → fdl commit
```

公開せずに確かめるときは、手元の DuckDB ファイルに作ります。

```bash
uv run python -c "import main; main.fetch()"
uv run dbt build --profiles-dir ci
```

- `pipelines/cot.py` が CFTC の API から 7 つの表の全期間（CSV で約 1.2GB）を取得します。API が数える件数と行数が違うと止まります
- 毎回、全期間を取得して表を作り直します。取得は約 3 分、dbt は約 20 秒です
- 元の列名は報告ごとに付け方が違います。区分と列の対応は `models/commitments_of_traders/stg/` にあります
- `tests/published_at_is_release_time.sql` が失敗したときは、CFTC が過去の行を登録し直しています。`macros/cot.sql` の `published_at` の範囲を見直します
