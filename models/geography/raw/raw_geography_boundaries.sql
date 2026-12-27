{# LSOA の境界と都市・農村の区分。形は簡略化した WKB #}

select * from read_csv('data/small_areas/boundaries.csv', header = true, all_varchar = true, max_line_size = 20000000)
