{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "Country of birth: Total; measures: Value" as total_residents,
    "Country of birth: Europe: United Kingdom; measures: Value" as residents_born_in_uk,
    "Country of birth: Europe: EU countries; measures: Value" as residents_born_in_eu,
    "Country of birth: Europe: Non-EU countries; measures: Value" as residents_born_in_other_europe,
    "Country of birth: Africa; measures: Value" as residents_born_in_africa,
    "Country of birth: Middle East and Asia; measures: Value" as residents_born_in_middle_east_and_asia,
    "Country of birth: The Americas and the Caribbean; measures: Value" as residents_born_in_americas,
    "Country of birth: Antarctica and Oceania (including Australasia) and Other; measures: Value" as residents_born_in_oceania_and_other,
    "Country of birth: British Overseas ; measures: Value" as residents_born_in_british_overseas,
    source_url
from {{ census_table('004') }}
order by area_level, area_code
