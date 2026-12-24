# ビルドと更新

データセットの概要は [README.md](README.md) にあります。ここにはこのリポジトリでデータセットをビルド・更新する手順を書きます。

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 更新は git -C shared pull
uv sync
scripts/build.sh   # fdl checkout → python main.py → fdl commit
```

ons.gov.uk から、データセットごとの CSV を取得します（32 個で 11 分ほど）。配布元の[回数の上限](https://developer.ons.gov.uk/bots/)があるので、1 本ずつ間を空けて取ります。毎週月曜に取り直します。

## データセットを足す

`pipelines/ons.py` の `DATASETS` に、データセットの ID と ons.gov.uk のページのパスを足します。対象は、ページに「time series」の CSV があるデータセットです。更新が終わったデータセットは入れていません。
