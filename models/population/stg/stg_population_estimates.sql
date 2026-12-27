{# 1 行が 1 LSOA の 1 年。人数の列は f0 が 0 歳の女性、m90 が 90 歳以上の男性 #}

select
    "LSOA 2021 Code" as lsoa_code,
    year,
    source_url,
    columns('^([FM][0-9]+)')::integer as '\1'
from {{ ref('raw_population_estimates') }}
