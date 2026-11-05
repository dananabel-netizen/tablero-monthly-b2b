-- Frecuencia de compra — agencias por segmento de bookings en el mes
-- Query 08 | Fuente: analytics.b2b_fact_html_conversion (canal HotelDo)
-- Segmento = cantidad de bookings de la agencia en el mes. El total por mes = agencias compradoras (query 07).

with o as (
    select partner_id, event_month as month, sum(booking) as n
    from analytics.b2b_fact_html_conversion
    where channel like '%hoteldo%'
        and event_date >= date '2025-01-01'
    group by 1, 2
    having sum(booking) > 0
)
select
    month,
    case when n <= 3 then '1-3' when n <= 10 then '4-10' when n <= 20 then '11-20' when n <= 30 then '21-30' when n <= 50 then '31-50' when n <= 100 then '51-100' else '>100' end as segmento,
    count(*) as agencias
from o
group by 1, 2
order by 1, 2
