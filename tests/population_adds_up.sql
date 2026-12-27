-- 地域の種類ごとの合計が、どれも全体の人口に一致する（地方はイングランドの人口に一致する）
with totals as (
    select
        year,
        sum(total_residents) filter (where area_level = 'england_and_wales') as whole,
        sum(total_residents) filter (where area_level = 'country') as countries,
        sum(total_residents) filter (where area_level = 'local_authority') as local_authorities,
        sum(total_residents) filter (where area_level = 'msoa') as msoas,
        sum(total_residents) filter (where area_level = 'lsoa') as lsoas,
        sum(total_residents) filter (where area_level = 'region') as regions,
        sum(total_residents) filter (where area_code = 'E92000001') as england
    from {{ ref('population_residents_by_area_annual') }}
    group by year
)

select * from totals
where whole != countries or whole != local_authorities or whole != msoas or whole != lsoas or england != regions
