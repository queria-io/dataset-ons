{# 1 行が 1 LSOA。上位の地域のコードと名前、面積、境界を 1 行にまとめる #}

with local_authorities as (
    select distinct
        "LSOA 2021 Code" as lsoa_code,
        "LSOA 2021 Name" as lsoa_name,
        "LAD 2025 Code" as local_authority_code,
        "LAD Name" as local_authority_name
    from {{ ref('raw_population_estimates') }}
)

select
    lsoa_code,
    lsoa_name,
    MSOA21CD as msoa_code,
    MSOA21NM as msoa_name,
    local_authority_code,
    local_authority_name,
    RGN25CD as region_code,
    RGN25NM as region_name,
    case left(lsoa_code, 1) when 'E' then 'E92000001' when 'W' then 'W92000004' end as country_code,
    case left(lsoa_code, 1) when 'E' then 'England' when 'W' then 'Wales' end as country_name,
    'K04000001' as england_and_wales_code,
    'England and Wales' as england_and_wales_name,
    RUC21NM as rural_urban_class,
    "Land count (Area in Hectares)"::double * 10000 as land_area_m2,
    st_geomfromhexwkb(wkb) as geometry
from local_authorities
join {{ ref('raw_geography_msoas') }} as msoas on lsoa_code = msoas.LSOA21CD
join {{ ref('raw_geography_boundaries') }} as boundaries on lsoa_code = boundaries.LSOA21CD
join {{ ref('raw_geography_area_measurements') }} as measurements on lsoa_code = measurements.LSOA21CD
left join {{ ref('raw_geography_regions') }} as regions on local_authority_code = LAD25CD
