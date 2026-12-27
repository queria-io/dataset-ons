{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "Distance travelled to work: Total: All usual residents aged 16 years and over in employment the week before the census" as total_employed_residents,
    "Distance travelled to work: Less than 2km" as residents_under_2_km,
    "Distance travelled to work: 2km to less than 5km" as residents_2_to_5_km,
    "Distance travelled to work: 5km to less than 10km" as residents_5_to_10_km,
    "Distance travelled to work: 10km to less than 20km" as residents_10_to_20_km,
    "Distance travelled to work: 20km to less than 30km" as residents_20_to_30_km,
    "Distance travelled to work: 30km to less than 40km" as residents_30_to_40_km,
    "Distance travelled to work: 40km to less than 60km" as residents_40_to_60_km,
    "Distance travelled to work: 60km and over" as residents_60_km_or_more,
    "Distance travelled to work: Works mainly from home" as work_from_home_residents,
    "Distance travelled to work: Works mainly at an offshore installation, in no fixed place, or outside the UK" as no_fixed_workplace_residents,
    source_url
from {{ census_table('058') }}
order by area_level, area_code
