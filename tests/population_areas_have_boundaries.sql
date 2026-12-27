-- 人口のある地域がすべて地域の一覧にあり、境界を持つ。イングランドの小地域と自治体は地方が決まっている
select area_code, 'missing' as problem
from {{ ref('population_residents_by_area_annual') }}
left join {{ ref('geography_areas') }} using (area_code)
where geometry is null or not st_isvalid(geometry)
union all
select area_code, 'region'
from {{ ref('geography_areas') }}
where country_code = 'E92000001' and area_level != 'country' and region_code is null
