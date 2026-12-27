{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "Occupation (current): Total: All usual residents aged 16 years and over in employment the week before the census" as total_employed_residents,
    "Occupation (current): 1. Managers, directors and senior officials" as managers,
    "Occupation (current): 2. Professional occupations" as professional_workers,
    "Occupation (current): 3. Associate professional and technical occupations" as associate_professional_workers,
    "Occupation (current): 4. Administrative and secretarial occupations" as administrative_workers,
    "Occupation (current): 5. Skilled trades occupations" as skilled_trades_workers,
    "Occupation (current): 6. Caring, leisure and other service occupations" as caring_and_leisure_workers,
    "Occupation (current): 7. Sales and customer service occupations" as sales_workers,
    "Occupation (current): 8. Process, plant and machine operatives" as machine_operatives,
    "Occupation (current): 9. Elementary occupations" as elementary_workers,
    source_url
from {{ census_table('063') }}
order by area_level, area_code
