select
    "Postcode" as postcode,
    "Sex (2 categories) Code" as sex_code,
    "Sex (2 categories) Label" as sex,
    "Count"::integer as residents
from {{ ref('raw_census_p001') }}
