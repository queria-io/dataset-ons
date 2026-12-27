{# 1 行が 1 地域 #}

select
    area_level,
    area_code,
    area_name,
    "Household composition: Total; measures: Value" as total_households,
    "Household composition: One person household; measures: Value" as one_person_households,
    "Household composition: One person household: Aged 66 years and over; measures: Value" as one_person_households_age_66_or_older,
    "Household composition: Single family household; measures: Value" as single_family_households,
    "Household composition: Single family household: All aged 66 years and over; measures: Value" as single_family_households_age_66_or_older,
    "Household composition: Single family household: Married or civil partnership couple; measures: Value" as married_couple_households,
    "Household composition: Single family household: Married or civil partnership couple: Dependent children; measures: Value" as married_couple_households_with_dependent_children,
    "Household composition: Single family household: Cohabiting couple family; measures: Value" as cohabiting_couple_households,
    "Household composition: Single family household: Cohabiting couple family: With dependent children; measures: Value" as cohabiting_couple_households_with_dependent_children,
    "Household composition: Single family household: Lone parent family; measures: Value" as lone_parent_households,
    "Household composition: Single family household: Lone parent family: With dependent children; measures: Value" as lone_parent_households_with_dependent_children,
    "Household composition: Other household types; measures: Value" as other_households,
    source_url
from {{ census_table('003') }}
order by area_level, area_code
