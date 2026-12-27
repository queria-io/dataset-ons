{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "Accommodation type: Total: All households" as total_households,
    "Accommodation type: Detached" as detached_households,
    "Accommodation type: Semi-detached" as semi_detached_households,
    "Accommodation type: Terraced" as terraced_households,
    "Accommodation type: In a purpose-built block of flats or tenement" as purpose_built_flat_households,
    "Accommodation type: Part of a converted or shared house, including bedsits" as converted_or_shared_house_households,
    "Accommodation type: Part of another converted building, for example, former school, church or warehouse" as other_converted_building_households,
    "Accommodation type: In a commercial building, for example, in an office building, hotel or over a shop" as commercial_building_households,
    "Accommodation type: A caravan or other mobile or temporary structure" as mobile_home_households,
    source_url
from {{ census_table('044') }}
order by area_level, area_code
