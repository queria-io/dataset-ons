select postcode from {{ ref('census_residents_by_postcode_and_sex') }}
group by postcode
having postcode is null or count(*) <> 2 or count(distinct sex_code) <> 2
    or count(residents) <> 2 or min(residents) < 0 or count(sex) <> 2
union all
select postcode from {{ ref('census_households_by_postcode') }}
group by postcode
having postcode is null or count(*) <> 1 or count(households) <> 1 or min(households) < 1
