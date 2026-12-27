-- 地域のコードが重ならず、人口の表に同じ地域・年・階級の行が 2 つ無い
select 'areas' as table_name, area_code as key from {{ ref('geography_areas') }} group by area_code having count(*) > 1
union all
select 'residents', area_code
from {{ ref('population_residents_by_area_annual') }} group by area_code, year having count(*) > 1
union all
select 'residents_sex_age', area_code
from {{ ref('population_residents_by_area_sex_age_annual') }} group by area_code, year, sex, age_from having count(*) > 1
