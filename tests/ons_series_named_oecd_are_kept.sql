-- 除くのは労働市場統計にある ほかの国の値だけで、題名に OECD・Eurostat が入る ONS の系列は残っている。
-- HBZD は OECD 諸国（ほかの分類に入らない国）との貿易の収支、CEK6 は英国の財産所得の支払い
select expected.*
from (values ('mret', 'HBZD'), ('edp', 'CEK6')) as expected(dataset_id, series_id)
where (dataset_id, series_id) not in (select (dataset_id, series_id) from {{ ref('series') }})
