select
    s.*,
    d.source_url
from {{ ref('stg_series') }} s
join {{ ref('stg_datasets') }} d using (dataset_id)
order by s.dataset_id, s.series_id
