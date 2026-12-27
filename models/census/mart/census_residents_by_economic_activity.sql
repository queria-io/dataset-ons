{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "Economic activity status: Total: All usual residents aged 16 years and over" as total_residents,
    "Economic activity status: Economically active (excluding full-time students)" as economically_active_residents,
    "Economic activity status: Economically active (excluding full-time students):In employment" as employed_residents,
    "Economic activity status: Economically active (excluding full-time students): In employment: Employee: Part-time" as part_time_employees,
    "Economic activity status: Economically active (excluding full-time students): In employment: Employee: Full-time" as full_time_employees,
    "Economic activity status: Economically active (excluding full-time students):In employment:Self-employed with employees" as self_employed_residents_with_employees,
    "Economic activity status: Economically active (excluding full-time students):In employment:Self-employed without employees" as self_employed_residents_without_employees,
    "Economic activity status: Economically active (excluding full-time students): Unemployed" as unemployed_residents,
    "Economic activity status: Economically active and a full-time student" as economically_active_students,
    "Economic activity status: Economically inactive" as economically_inactive_residents,
    "Economic activity status: Economically inactive: Retired" as retired_residents,
    "Economic activity status: Economically inactive: Student" as inactive_students,
    "Economic activity status: Economically inactive: Looking after home or family" as residents_looking_after_home,
    "Economic activity status: Economically inactive: Long-term sick or disabled" as long_term_sick_or_disabled_residents,
    "Economic activity status: Economically inactive: Other" as other_inactive_residents,
    source_url
from {{ census_table('066') }}
order by area_level, area_code
