{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "Household size: Total: All household spaces; measures: Value" as total_households,
    "Household size: 1 person in household; measures: Value" as one_person_households,
    "Household size: 2 people in household; measures: Value" as two_person_households,
    "Household size: 3 people in household; measures: Value" as three_person_households,
    "Household size: 4 people in household; measures: Value" as four_person_households,
    "Household size: 5 people in household; measures: Value" as five_person_households,
    "Household size: 6 people in household; measures: Value" as six_person_households,
    "Household size: 7 people in household; measures: Value" as seven_person_households,
    "Household size: 8 or more people in household; measures: Value" as eight_or_more_person_households,
    source_url
from {{ census_table('017') }}
order by area_level, area_code
