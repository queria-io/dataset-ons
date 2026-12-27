-- 国勢調査のどの表にも geography.areas のすべての地域が 1 行ずつあり、値が欠けていない
{% set tables = [
    'census_employed_residents_by_occupation',
    'census_employed_residents_by_travel_distance',
    'census_employed_residents_by_travel_method',
    'census_households_by_accommodation_type',
    'census_households_by_car_availability',
    'census_households_by_composition',
    'census_households_by_size',
    'census_households_by_tenure',
    'census_residents_by_country_of_birth',
    'census_residents_by_economic_activity',
    'census_residents_by_general_health',
    'census_residents_by_qualification'
] %}

{% for table in tables %}
select '{{ table }}' as table_name, count(*) as rows_with_all_values, count(distinct area_code) as areas
from {{ ref(table) }}
where columns(*) is not null
having count(*) != (select count(*) from {{ ref('geography_areas') }}) or count(distinct area_code) != count(*)
{% if not loop.last %}union all{% endif %}
{% endfor %}
