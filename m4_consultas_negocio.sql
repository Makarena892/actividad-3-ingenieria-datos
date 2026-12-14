-- Proyecto RetailPro
-- Curso: Data Analytics - Coderhouse
-- Modulo 4: Consultas SQL de negocio
-- Pre-entrega 4

USE Ventas_Tech_DB;
GO

-- CONSULTA 1: Resumen ejecutivo mensual

SELECT
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;


-- CONSULTA 2: Ranking de productos

SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;


-- CONSULTA 3: Clientes recurrentes

SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY cantidad_pedidos DESC;


-- CONSULTA 4: Productos por encima o por debajo del promedio

;WITH facturacion_productos AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)

SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (
            SELECT AVG(total_facturado)
            FROM facturacion_productos
        ) THEN 'Por encima'
        ELSE 'Por debajo'
    END AS clasificacion
FROM facturacion_productos
ORDER BY total_facturado DESC;

-- =====================================
-- HALLAZGOS DEL ANALISIS
-- =====================================

-- Hallazgo 1:
-- Durante marzo de 2024 se registraron un total
-- de 10 pedidos, con una facturacion
-- de 6444.00 y un ticket promedio de 644.400000.

-- Hallazgo 2:
-- El producto con ID 1 fue el de mayor
-- facturacion, generando un total de 3600.00.

-- Hallazgo 3:
-- Se identificaron 5 clientes recurrentes
-- que realizaron mas de un pedido durante
-- el periodo analizado.



