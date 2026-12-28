---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: geography.areas
title:
  ja: イングランドとウェールズの地域と境界
  en: Areas of England and Wales with boundaries
description:
  ja: |-
    小地域（LSOA・MSOA）、自治体、地方、国の一覧と境界です。1 行が 1 地域です。

    - area_level で地域の種類を 1 つに絞ってから使ってください
    - 小地域は 2021 年の国勢調査、自治体は 2025 年の区割りです
    - 境界は簡略化した形です。面積は land_area_m2 を使ってください
  en: |-
    Small areas (LSOAs and MSOAs), local authorities, regions and countries, with boundaries. One row is one area.

    - Filter area_level to one kind of area before use
    - Small areas are from the 2021 Census. Local authorities are as of 2025
    - Boundaries are simplified. Use land_area_m2 for areas
primary_key: [area_code]
sources: [geography]
columns:
  - name: area_level
    title:
      ja: "地域の種類"
      en: "Kind of area"
    description:
      ja: "lsoa（約 1,700 人）、msoa（約 8,500 人）、自治体、イングランドの地方、国、全体の 6 種類"
      en: "One of lsoa (about 1,700 people), msoa (about 8,500 people), local_authority, region (England only), country and england_and_wales"
    dimension: categorical
  - name: area_code
    title:
      ja: "地域コード"
      en: "Area code"
    description:
      ja: "9 桁の GSS コード。例は E09000001（シティ・オブ・ロンドン）"
      en: "9-character GSS code. An example is E09000001 (City of London)"
  - name: area_name
    title:
      ja: "地域名"
      en: "Area name"
  - name: msoa_code
    title:
      ja: "MSOA のコード"
      en: "MSOA code"
    description:
      ja: "この LSOA が入る MSOA。lsoa の行だけにある"
      en: "The MSOA that contains the LSOA. Only for LSOAs"
  - name: local_authority_code
    title:
      ja: "自治体コード"
      en: "Local authority code"
    description:
      ja: "lsoa・msoa・local_authority の行だけにある"
      en: "Only for LSOAs, MSOAs and local authorities"
  - name: region_code
    title:
      ja: "地方コード"
      en: "Region code"
    description:
      ja: "イングランドだけにある。国の行には無い"
      en: "Only for areas in England. NULL for countries"
  - name: country_code
    title:
      ja: "国コード"
      en: "Country code"
    description:
      ja: "E92000001 はイングランド、W92000004 はウェールズ"
      en: "E92000001 is England and W92000004 is Wales"
  - name: rural_urban_class
    title:
      ja: "都市と農村の区分"
      en: "Rural or urban class"
    description:
      ja: "2021 年の区分の英語名。都市か農村かと、大きな町に近いかで分ける。lsoa の行だけにある"
      en: "2021 Rural Urban Classification, by settlement size and distance to a major town or city. Only for LSOAs"
    dimension: categorical
  - name: land_area_m2
    title:
      ja: "陸地の面積"
      en: "Land area"
    description:
      ja: "単位は㎡。湖や川などの水面を含まない"
      en: "In square meters, without inland water"
  - name: latitude
    title:
      ja: "代表点の緯度"
      en: "Latitude"
    description:
      ja: "境界の内側にある 1 点。中心とは限らない"
      en: "A point inside the boundary, not always its center"
  - name: longitude
    title:
      ja: "代表点の経度"
      en: "Longitude"
    description:
      ja: "境界の内側にある 1 点。中心とは限らない"
      en: "A point inside the boundary, not always its center"
  - name: geometry
    title:
      ja: "境界"
      en: "Boundary"
    description:
      ja: "WGS84（EPSG:4326）の経度・緯度。海岸では干潮時の線まで含む"
      en: "Longitude and latitude in WGS 84 (EPSG:4326). On the coast, areas extend to mean low water"
  - name: source_url
    title:
      ja: "出典 URL"
      en: "Source URL"
    description:
      ja: "LSOA の境界の配布元。ほかの地域の境界も、ここから作っている"
      en: "The source of the LSOA boundaries, from which all other boundaries are built"
---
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
