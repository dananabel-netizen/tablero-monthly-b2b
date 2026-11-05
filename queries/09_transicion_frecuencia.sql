-- Transición de segmento de frecuencia — mes anterior → mes actual
-- Query 09 | Fuente: analytics.b2b_fact_html_conversion (canal HotelDo)
-- 'Nueva' = agencia que compra en el mes y no compró el mes anterior.
-- Churn no se guarda: el tablero lo calcula (agencias del mes anterior que no aparecen este mes).
-- Para enero 2025 hace falta traer diciembre 2024 (por eso el filtro arranca en 2024-12-01).

with o as (
    select partner_id, event_month as m, sum(booking) as n
    from analytics.b2b_fact_html_conversion
    where channel like '%hoteldo%'
        and event_date >= date '2024-12-01'
    group by 1, 2
    having sum(booking) > 0
),
s as (
    select partner_id, m,
        case when n <= 3 then '1-3' when n <= 10 then '4-10' when n <= 20 then '11-20' when n <= 30 then '21-30' when n <= 50 then '31-50' when n <= 100 then '51-100' else '>100' end as seg,
        (m / 100) * 12 + m % 100 as mi
    from o
)
select
    c.m as month,
    coalesce(pv.seg, 'Nueva') as desde,
    c.seg as hacia,
    count(*) as agencias
from s c
left join s pv on pv.partner_id = c.partner_id and pv.mi = c.mi - 1
where c.m >= 202501
group by 1, 2, 3
order by 1, 2, 3
