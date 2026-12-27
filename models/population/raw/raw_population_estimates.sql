{# LSOA ごとの人口。1 行が 1 LSOA の 1 年で、男女別の 1 歳ごとの人数が横に並ぶ #}

select * from read_parquet('data/small_areas/population_*.parquet', union_by_name = true)
