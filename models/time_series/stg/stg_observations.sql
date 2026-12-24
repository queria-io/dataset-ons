{# 時期の書き方は 2025、2025 Q3、2025 NOV の 3 つ #}

select
    dataset_id,
    cdid as series_id,
    case
        when length(period) = 4 then 'annual'
        when period like '____ Q_' then 'quarterly'
        else 'monthly'
    end as frequency,
    case
        when length(period) = 4 then make_date(cast(period as integer), 1, 1)
        when period like '____ Q_'
            then make_date(cast(period[1:4] as integer), cast(period[7] as integer) * 3 - 2, 1)
        else strptime(period || ' 01', '%Y %b %d')::date
    end as period_start,
    cast(value as double) as value
from {{ ref('raw_observations') }}
