-- 公表された合計に一致する（人口 https://www.nomisweb.co.uk/datasets/c2021ts037 、世帯数 https://www.nomisweb.co.uk/datasets/c2021ts054 ）
select 'residents' as measure, total_residents as total
from {{ ref('census_residents_by_general_health') }}
where area_code = 'K04000001' and total_residents != 59597542
union all
select 'households', total_households
from {{ ref('census_households_by_tenure') }}
where area_code = 'K04000001' and total_households != 24783199
