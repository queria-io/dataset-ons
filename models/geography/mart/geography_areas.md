# 使うときの注意

- MSOA・自治体・地方・国の境界と面積は、LSOA を合わせて作っています
- 境界は、隣どうしの線を合わせたまま簡略化しています。LSOA の面積の違いは、半分の地域で 0.1% 以下、大きい所で 4% ほどです。住所や座標がどの LSOA に入るかを調べると、境目の近くでは配布元の細かい境界と結果が違うことがあります
- 境界は干潮時の線（mean low water）までの範囲なので、河口や干潟を含みます。`land_area_m2` は海岸線までの陸地の面積です
- 同じ自治体でも、区割りが変わるとコードが変わります。ほかの年の統計と結合するときは、自治体の区割りの年を確かめてください

2025 年の人口密度が高い自治体を出す例です。

```sql
SELECT a.area_name, p.total_residents / (a.land_area_m2 / 1e6) AS residents_per_km2
FROM ons.geography.areas a
JOIN ons.population.residents_by_area_annual p USING (area_level, area_code)
WHERE a.area_level = 'local_authority' AND p.year = 2025
ORDER BY residents_per_km2 DESC
LIMIT 10;
```
