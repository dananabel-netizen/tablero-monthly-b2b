-- Agencias compradoras por país
-- Query 10 | Fuente: analytics.b2b_fact_html_conversion (canal HotelDo)
-- La suma por mes coincide con agencias compradoras (query 07).

select
    event_month as month,
    country,
    count(distinct partner_id) as agencias
from analytics.b2b_fact_html_conversion
where channel like '%hoteldo%'
    and event_date >= date '2025-01-01'
    and booking > 0
group by 1, 2
order by 1, 3 desc
