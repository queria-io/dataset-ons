{# LSOA ごとの人数を、上位の地域ごとに合計する。縦長にする前に合計して、扱う行を少なくする #}

{% for level in ['lsoa', 'msoa', 'local_authority', 'region', 'country', 'england_and_wales'] %}
select
    '{{ level }}' as area_level,
    {{ level }}_code as area_code,
    any_value({{ level }}_name) as area_name,
    year,
    any_value(source_url) as source_url,
    sum(columns('^([FM][0-9]+)$')) as '\1'
from {{ ref('stg_population_estimates') }}
join {{ ref('stg_geography_lsoas') }} using (lsoa_code)
where {{ level }}_code is not null
group by {{ level }}_code, year
{% if not loop.last %}union all{% endif %}
{% endfor %}
