{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "Number of cars or vans: Total: All households" as total_households,
    "Number of cars or vans: No cars or vans in household" as no_car_households,
    "Number of cars or vans: 1 car or van in household" as one_car_households,
    "Number of cars or vans: 2 cars or vans in household" as two_car_households,
    "Number of cars or vans: 3 or more cars or vans in household" as three_or_more_car_households,
    source_url
from {{ census_table('045') }}
order by area_level, area_code
