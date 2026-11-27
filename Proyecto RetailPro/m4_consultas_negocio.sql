--------------------------------------------------------------------
-- USAMOS LA BASE DE DATOS Ventas_Tech_DB
--------------------------------------------------------------------
USE Ventas_Tech_DB
--------------------------------------------------------------------
-- CONSULTA 1 - Resumen Mensual
-- Total facturado, cantidad de pedidos y ticket promedio por mes.
--------------------------------------------------------------------
SELECT  
    MONTH (fecha_venta) AS MES,
    SUM (cantidad * precio_unitario) AS total_facturado,
    COUNT (*) AS cantidad_pedidos,
    CAST (AVG (cantidad * precio_unitario) AS decimal(10,2))ticket_promedio
FROM ventas
GROUP BY MONTH (fecha_venta);

--------------------------------------------------------------------
-- CONSULTA 2 - Ranking de productos
-- Top 5 de id_producto por total facturado, con unidades vendidas.
--------------------------------------------------------------------

SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_generado
FROM ventas
GROUP BY id_producto
ORDER BY total_generado DESC;

--------------------------------------------------------------------------
-- CONSULTA 3 - Clientes Recurrentes
-- Clientes con mas de un pedido, con cantidad de pedidos y total gastado.
--------------------------------------------------------------------------

SELECT 
    id_cliente,
    COUNT (*) AS cantidad_pedidos,
    SUM (cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT (cantidad) > 1
ORDER BY total_gastado DESC;

----------------------------------------------------------------------
-- CONSULTA 4 - Productos por encima / por debajo del promedio
-- Primero se calcula el total facturado por producto y luego se
-- compara si la facturacion esta por encima o por debajo del promedio.
----------------------------------------------------------------------

WITH facturacion_por_producto AS (
    SELECT
        id_producto,
        SUM (precio_unitario * cantidad) AS total_facturado
        FROM ventas
        GROUP BY id_producto
)
SELECT 
    id_producto,
    total_facturado,
    CASE 
        WHEN total_facturado >= (SELECT AVG(total_facturado) FROM facturacion_por_producto)
            THEN 'Por encima'
            ELSE 'Por debajo'
    END AS facturacion
FROM facturacion_por_producto
ORDER BY total_facturado DESC;

-- ========================================================================================
-- HALLAZGOS
-- 1_ El producto 1 lidera la tabla de ranking y representa el 69% de la facturacion total.
-- 2_ Son 5 los clientes mas recurrentes y el cliente 1 es el que mas gasto.
-- 3_ Por encima de la facturacion quedaron 2 productos mientras que por debajo quedaron 4,
--    hay 6 productos que concentran la facturacion total.
-- ========================================================================================

