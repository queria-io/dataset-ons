select "Postcode" as postcode, "Count"::integer as households
from {{ ref('raw_census_p002') }}
