-- Agencias Compradoras por mes
-- Query 07 | Fuente: analytics.b2b_fact_html_conversion (reemplaza bi_web_traffic, que daba timeout)
-- Compradora = partner_id con booking > 0 en canal HotelDo
-- CRV del tablero = compradoras / buscadoras * 100 (query 06)

select
    event_month                                                  as month,   -- AAMM (ej. 2610)
    count(distinct case when booking > 0 then partner_id end)    as compradoras
from analytics.b2b_fact_html_conversion
where channel like '%hoteldo%'
    and event_date >= date '2025-01-01'
group by 1
order by 1
