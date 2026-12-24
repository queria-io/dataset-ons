-- 値の系列は、系列の一覧に必ずある
select distinct dataset_id, series_id
from {{ ref('observations') }}
where (dataset_id, series_id) not in (select (dataset_id, series_id) from {{ ref('series') }})
