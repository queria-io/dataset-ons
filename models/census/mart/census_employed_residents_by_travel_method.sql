{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "Method of travel to workplace: Total: All usual residents aged 16 years and over in employment the week before the census" as total_employed_residents,
    "Method of travel to workplace: Work mainly at or from home" as work_from_home_residents,
    "Method of travel to workplace: Underground, metro, light rail, tram" as underground_or_tram_residents,
    "Method of travel to workplace: Train" as train_residents,
    "Method of travel to workplace: Bus, minibus or coach" as bus_residents,
    "Method of travel to workplace: Taxi" as taxi_residents,
    "Method of travel to workplace: Motorcycle, scooter or moped" as motorcycle_residents,
    "Method of travel to workplace: Driving a car or van" as car_driver_residents,
    "Method of travel to workplace: Passenger in a car or van" as car_passenger_residents,
    "Method of travel to workplace: Bicycle" as bicycle_residents,
    "Method of travel to workplace: On foot" as walking_residents,
    "Method of travel to workplace: Other method of travel to work" as other_method_residents,
    source_url
from {{ census_table('061') }}
order by area_level, area_code
