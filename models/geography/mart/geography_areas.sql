{# LSOA を上位の地域にまとめる。どの地域も LSOA を合わせたものなので、境界は LSOA の形をつなぐ #}

{% set levels = ['lsoa', 'msoa', 'local_authority', 'region', 'country', 'england_and_wales'] %}

with areas as (
    {% for level in levels %}
    select
        '{{ level }}' as area_level,
        {{ level }}_code as area_code,
        any_value({{ level }}_name) as area_name,
        {{ 'any_value(msoa_code)' if level == 'lsoa' else 'null' }} as msoa_code,
        {{ 'any_value(local_authority_code)' if level in ['lsoa', 'msoa', 'local_authority'] else 'null' }} as local_authority_code,
        {{ 'any_value(region_code)' if level in ['lsoa', 'msoa', 'local_authority', 'region'] else 'null' }} as region_code,
        {{ 'any_value(country_code)' if level != 'england_and_wales' else 'null' }} as country_code,
        {{ 'any_value(rural_urban_class)' if level == 'lsoa' else 'null' }} as rural_urban_class,
        sum(land_area_m2) as land_area_m2,
        {{ 'any_value(geometry)' if level == 'lsoa' else 'st_union_agg(geometry)' }} as geometry
    from {{ ref('stg_geography_lsoas') }}
    where {{ level }}_code is not null
    group by {{ level }}_code
    {% if not loop.last %}union all{% endif %}
    {% endfor %}
)

select
    area_level,
    area_code,
    area_name,
    msoa_code,
    local_authority_code,
    region_code,
    country_code,
    rural_urban_class,
    land_area_m2,
    st_y(st_pointonsurface(geometry)) as latitude,
    st_x(st_pointonsurface(geometry)) as longitude,
    geometry,
    'https://services1.arcgis.com/ESMARspQHYMw9BZ9/arcgis/rest/services/LSOA_2021_EW_BFE_V10_RUC/FeatureServer' as source_url
from areas
order by area_level, area_code
