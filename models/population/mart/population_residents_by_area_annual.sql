{# 1 行が 1 地域の 1 年 #}

select
    area_level,
    area_code,
    any_value(area_name) as area_name,
    year,
    sum(residents)::integer as total_residents,
    sum(residents) filter (where sex = 'male')::integer as male_residents,
    sum(residents) filter (where sex = 'female')::integer as female_residents,
    sum(residents) filter (where age_from < 15)::integer as residents_age_0_to_14,
    sum(residents) filter (where age_from between 15 and 60)::integer as residents_age_15_to_64,
    sum(residents) filter (where age_from >= 65)::integer as residents_age_65_or_older,
    any_value(source_url) as source_url
from {{ ref('population_residents_by_area_sex_age_annual') }}
group by area_level, area_code, year
order by area_level, area_code, year
