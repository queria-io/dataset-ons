{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "Highest level of qualification: Total: All usual residents aged 16 years and over" as total_residents,
    "Highest level of qualification: No qualifications" as no_qualification_residents,
    "Highest level of qualification: Level 1 and entry level qualifications" as level_1_residents,
    "Highest level of qualification: Level 2 qualifications" as level_2_residents,
    "Highest level of qualification: Apprenticeship" as apprenticeship_residents,
    "Highest level of qualification: Level 3 qualifications" as level_3_residents,
    "Highest level of qualification: Level 4 qualifications and above" as level_4_or_higher_residents,
    "Highest level of qualification: Other qualifications" as other_qualification_residents,
    source_url
from {{ census_table('067') }}
order by area_level, area_code
