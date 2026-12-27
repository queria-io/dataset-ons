{# 国勢調査の 1 つの表。1 行が 1 地域で、値の列は配布元の列名のまま。

配布元の自治体は 2021 年の区割りなので、その後にコードが変わった自治体は、中の LSOA の値を足して作る #}
{% macro census_table(number) %}
(
    with published as (
        select "geography code" as area_code, columns(lambda c: c like '%: %')::integer, source_url
        from read_csv('data/census/ts{{ number }}.csv', header = true, all_varchar = true, delim = ',', quote = '"')
    ),

    recoded as (
        select areas.local_authority_code, sum(columns(lambda c: c like '%: %'))::integer, any_value(published.source_url)
        from published
        inner join {{ ref('geography_areas') }} as areas using (area_code)
        where areas.area_level = 'lsoa' and areas.local_authority_code not in (select area_code from published)
        group by areas.local_authority_code
    ),

    combined as (
        select * from published
        union all
        select * from recoded
    )

    select areas.area_level, areas.area_name, combined.*
    from combined
    inner join {{ ref('geography_areas') }} as areas using (area_code)
)
{% endmacro %}
