-- Agencias compradoras por producto
-- Query 11 | Fuente: analytics.bi_sales_fact_sales_recognition (ventas confirmadas, canal HotelDo)
-- Producto con la misma regla que el resto del tablero: por shopping_flow_source de la transacción,
-- 'Vuelo+Hotel' -> Paquete, 'Cart' (o Bundles) -> Carrito; el resto por producto.
-- Una agencia cuenta en cada producto que compró (la suma supera el total de compradoras).

select
    YEAR(bi.creation_date) * 100 + month(bi.creation_date) as month,
    case
        when t.shopping_flow_source = 'Vuelo+Hotel' then 'Paquete'
        when t.shopping_flow_source = 'Cart' or bi.product = 'Bundles' then 'Carrito'
        when bi.product in ('Busch Gardens','Espectáculos','Excursiones','SeaWorld') then bi.buy_type_code
        when bi.product = 'Asistencia al viajero' then 'Asistencia'
        else bi.product
    end as producto,
    count(distinct bi.partner_id) as agencias
from analytics.bi_sales_fact_sales_recognition bi
join lake.chewie_product p on p.reference_id = bi.origin_product_id
join lake.chewie_reservation c on p.reservation_id = c.oid and c.last_version = true
left join (
    select cast(transaction_code as varchar) as tc, max(shopping_flow_source) as shopping_flow_source
    from analytics.bi_transactional_fact_transactions
    where reservation_year_month >= date '2025-01-01'
    group by 1
) t on t.tc = cast(bi.transaction_code as varchar)
where bi.channel in ('hoteldo-html-platinum','hoteldo-html-gold','hoteldo-html-silver','hoteldo-html-classic')
    and bi.transaction_status = 'Confirmado'
    and bi.product not in ('Seguros de Autos')
    and p.status <> 'NO'
    and bi.gb > 0
    and bi.creation_date >= date '2025-01-01'
    and bi.partition_period >= '2025-01'
group by 1, 2
order by 1, 3 desc
