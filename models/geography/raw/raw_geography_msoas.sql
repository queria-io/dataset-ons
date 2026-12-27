{# LSOA が入る MSOA #}

select * from read_csv('data/small_areas/msoas.csv', header = true, all_varchar = true)
