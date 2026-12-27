{# LSOA の面積（ヘクタール） #}

select * from read_csv('data/small_areas/area_measurements.csv', header = true, all_varchar = true)
