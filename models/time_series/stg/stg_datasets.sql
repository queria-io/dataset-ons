select dataset_id, trim(title, E' \n') as title, trim(summary, E' \n') as summary, url as source_url
from {{ ref('raw_datasets') }}
