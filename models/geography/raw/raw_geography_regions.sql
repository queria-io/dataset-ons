{# イングランドの自治体が入る地方 #}

select * from read_csv('data/small_areas/regions.csv', header = true, all_varchar = true)
