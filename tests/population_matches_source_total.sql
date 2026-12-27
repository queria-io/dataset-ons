-- 男女・年齢別の人数の合計が、配布元の合計の列に一致する
select "LSOA 2021 Code" as lsoa_code, source.year, "Total"::integer as published, total_residents
from {{ ref('raw_population_estimates') }} as source
left join {{ ref('population_residents_by_area_annual') }} as residents
    on area_code = "LSOA 2021 Code" and residents.year = source.year
where total_residents is distinct from "Total"::integer
