-- 2025 年の国ごとの人口が、公表値（100 人単位に丸めた値）に一致する
-- https://www.ons.gov.uk/peoplepopulationandcommunity/populationandmigration/populationestimates/bulletins/populationestimatesforenglandandwales/mid2025
select area_name, total_residents, published
from (values ('E92000001', 58834800), ('W92000004', 3175200)) as v (area_code, published)
left join {{ ref('population_residents_by_area_annual') }} using (area_code)
where year = 2025 and round(total_residents, -2) != published
