-- Agencias Buscadoras por mes + searches
-- Query 06 | Fuente: analytics.b2b_fact_html_conversion (reemplaza bi_web_traffic, que daba timeout)
-- Buscadora = partner_id con flow_search_count > 0 en canal HotelDo

select
    event_month                                                        as month,   -- AAMM (ej. 2610)
    count(distinct case when flow_search_count > 0 then partner_id end) as buscadoras,
    sum(flow_search_count)                                             as searches
from analytics.b2b_fact_html_conversion
where channel like '%hoteldo%'
    and event_date >= date '2025-01-01'
group by 1
order by 1
