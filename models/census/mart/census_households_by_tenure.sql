{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "Tenure of household: Total: All households" as total_households,
    "Tenure of household: Owned" as owned_households,
    "Tenure of household: Owned: Owns outright" as owned_outright_households,
    "Tenure of household: Owned: Owns with a mortgage or loan" as owned_with_mortgage_households,
    "Tenure of household: Shared ownership" as shared_ownership_households,
    "Tenure of household: Social rented" as social_rented_households,
    "Tenure of household: Social rented: Rents from council or Local Authority" as council_rented_households,
    "Tenure of household: Social rented: Other social rented" as other_social_rented_households,
    "Tenure of household: Private rented" as private_rented_households,
    "Tenure of household: Lives rent free" as rent_free_households,
    source_url
from {{ census_table('054') }}
order by area_level, area_code
