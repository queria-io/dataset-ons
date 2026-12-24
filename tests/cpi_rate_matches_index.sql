-- 消費者物価の前年同月比（D7G7）が、指数（D7BT）から計算した値と合う。
-- 指数も率も小数 1 桁に丸めてあるので、丸めで生じうる差までは許す
with cpi as (
    select series_id, period_start, value from {{ ref('observations') }}
    where dataset_id = 'mm23' and frequency = 'monthly' and series_id in ('D7G7', 'D7BT')
)

select r.period_start, r.value, 100 * (i.value / p.value - 1) as expected
from cpi r
join cpi i on i.series_id = 'D7BT' and i.period_start = r.period_start
join cpi p on p.series_id = 'D7BT' and p.period_start = r.period_start - interval 1 year
where r.series_id = 'D7G7'
    and abs(r.value - 100 * (i.value / p.value - 1))
    > 0.05 + 100 * ((i.value + 0.05) / (p.value - 0.05) - i.value / p.value) + 1e-9
