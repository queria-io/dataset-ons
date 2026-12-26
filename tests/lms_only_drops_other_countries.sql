-- ほかの国の値として除くのは労働市場統計（lms）の系列だけで、題名に Eurostat が入る ONS の系列は残っている。
-- CEK6 は、Eurostat に報告する表にある英国の財産所得の支払い
select expected.*
from (values ('edp', 'CEK6')) as expected(dataset_id, series_id)
where (dataset_id, series_id) not in (select (dataset_id, series_id) from {{ ref('series') }})
