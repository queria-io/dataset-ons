{# 1 行が 1 地域の 1 年の、1 つの性別と 5 歳階級。1 歳ごとの人数は小地域では正確でないので、階級にまとめる #}

with single_ages as (
    unpivot {{ ref('int_population_by_area') }}
    on columns('^[FM][0-9]+$')
    into name sex_and_age value residents
)

select
    area_level,
    area_code,
    any_value(area_name) as area_name,
    year,
    case left(sex_and_age, 1) when 'F' then 'female' when 'M' then 'male' end as sex,
    substr(sex_and_age, 2)::integer // 5 * 5 as age_from,
    case when age_from < 90 then age_from + 4 end as age_to,
    sum(residents)::integer as residents,
    any_value(source_url) as source_url
from single_ages
group by area_level, area_code, year, sex, age_from
order by area_level, area_code, year, sex, age_from
