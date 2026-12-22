
-- PRE-ENTREGA 5: CONSULTAS CON JOINS
-- Proyecto: RetailPro
-- Motor: SQL Server

USE Ventas_Tech_DB;
GO

-- Incorporación de clientes y productos sin ventas

IF NOT EXISTS (SELECT 1 FROM clientes WHERE id_cliente = 6)
    INSERT INTO clientes
    (id_cliente, nombre, email, ciudad, fecha_registro)
    VALUES
    (6, 'Julián Ortiz', 'julian@mail.com', 'Salta', '2024-03-20');

IF NOT EXISTS (SELECT 1 FROM clientes WHERE id_cliente = 7)
    INSERT INTO clientes
    (id_cliente, nombre, email, ciudad, fecha_registro)
    VALUES
    (7, 'Sofía Paz', 'sofia@mail.com', 'Neuquén', '2024-03-22');

IF NOT EXISTS (SELECT 1 FROM productos WHERE id_producto = 7)
    INSERT INTO productos
    (id_producto, nombre_producto, id_categoria, precio, stock, activo)
    VALUES
    (7, 'Webcam HD', 2, 65.00, 25, 1);


-- CONSULTA 1: Vista base del proyecto (INNER JOIN)
-- Propósito: integrar la información comercial
-- para utilizarla posteriormente en Power BI.

SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad,
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas AS v
INNER JOIN clientes AS c
    ON v.id_cliente = c.id_cliente
INNER JOIN productos AS p
    ON v.id_producto = p.id_producto
INNER JOIN categorias AS cat
    ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta;

-- Hallazgo: se identificaron 10 ventas con información
-- de clientes, productos, categorías y ciudades,
-- lo que permite segmentar el análisis comercial.


-- CONSULTA 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: identificar clientes que nunca compraron
-- para generar acciones de contacto desde CRM.

SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;

-- Hallazgo: 2 clientes registrados nunca realizaron una compra.
-- CRM puede implementar acciones para incentivar su primera compra.


-- CONSULTA 3: Productos sin ventas (LEFT JOIN)
-- Propósito: identificar productos sin movimiento comercial.

SELECT
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM productos AS p
INNER JOIN categorias AS cat
    ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas AS v
    ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL;

-- Hallazgo: 1 producto, Webcam HD, no registra ventas.
-- El área de producto puede evaluar su visibilidad y promoción.


-- CONSULTA 4: Consolidado por origen (UNION ALL)
-- Propósito: comparar la facturación de dos períodos.

SELECT
    canal,
    SUM(total) AS total_canal
FROM (
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Hasta el 10/03/2024' AS canal
    FROM ventas
    WHERE fecha_venta < '20240311'

    UNION ALL

    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Desde el 11/03/2024' AS canal
    FROM ventas
    WHERE fecha_venta >= '20240311'
) AS consolidado
GROUP BY canal
ORDER BY total_canal DESC;

-- Hallazgo: el primer período registró una facturación
-- de 3620, frente a 2824 del segundo período.
