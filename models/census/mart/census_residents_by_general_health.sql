{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "General health: Total: All usual residents" as total_residents,
    "General health: Very good health" as very_good_health_residents,
    "General health: Good health" as good_health_residents,
    "General health: Fair health" as fair_health_residents,
    "General health: Bad health" as bad_health_residents,
    "General health: Very bad health" as very_bad_health_residents,
    source_url
from {{ census_table('037') }}
order by area_level, area_code
