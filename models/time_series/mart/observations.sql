{# 値。系列に絞り込んで読むことが多いので、系列・周期・時期の順に並べる #}

select o.*, d.source_url
from {{ ref('stg_observations') }} o
join {{ ref('stg_datasets') }} d using (dataset_id)
where (o.dataset_id, o.series_id) in (select (dataset_id, series_id) from {{ ref('stg_series') }})
order by o.series_id, o.dataset_id, o.frequency, o.period_start
