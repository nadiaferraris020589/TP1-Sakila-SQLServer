USE Sakila;
GO

-- 1. Ranking de Clientes
-- Lista los 10 clientes que más dinero han gastado en alquileres.
-- Muestra el ID del cliente, nombre completo, cantidad de películas
-- alquiladas y total pagado.

SELECT TOP 10
    c.id_cliente,
    CONCAT(c.nombre, ' ', c.apellido) AS nombre_completo,
    COUNT(DISTINCT p.id_alquiler) AS cantidad_peliculas_alquiladas,
    SUM(p.importe) AS total_pagado
FROM Cliente AS c
INNER JOIN Pago AS p
    ON c.id_cliente = p.id_cliente
GROUP BY
    c.id_cliente,
    c.nombre,
    c.apellido
ORDER BY
    total_pagado DESC;
GO


-- 2. Rendimiento de Categorías por Tienda
-- Muestra el total de ingresos generado por cada categoría,
-- desglosado por tienda.

SELECT
    i.id_tienda,
    c.nombre AS categoria,
    SUM(p.importe) AS total_ingresos
FROM Pago AS p
INNER JOIN Alquiler AS a
    ON p.id_alquiler = a.id_alquiler
INNER JOIN Inventario AS i
    ON a.id_inventario = i.id_inventario
INNER JOIN Pelicula_Categoria AS pc
    ON i.id_pelicula = pc.id_pelicula
INNER JOIN Categoria AS c
    ON pc.id_categoria = c.id_categoria
GROUP BY
    i.id_tienda,
    c.nombre
ORDER BY
    i.id_tienda,
    total_ingresos DESC;
GO


-- 3. Análisis de Inventario No Retornado
-- Lista las películas alquiladas hace más de 15 días que aún
-- no fueron devueltas e incluye los datos del cliente.

SELECT
    p.titulo,
    CONCAT('Tienda ', i.id_tienda) AS nombre_tienda,
    a.fecha_alquiler,
    a.fecha_devolucion,
    c.id_cliente,
    CONCAT(c.nombre, ' ', c.apellido) AS nombre_cliente
FROM Alquiler AS a
INNER JOIN Inventario AS i
    ON a.id_inventario = i.id_inventario
INNER JOIN Pelicula AS p
    ON i.id_pelicula = p.id_pelicula
INNER JOIN Cliente AS c
    ON a.id_cliente = c.id_cliente
WHERE
    a.fecha_devolucion IS NULL
    AND a.fecha_alquiler < DATEADD(DAY, -15, GETDATE())
ORDER BY
    a.fecha_alquiler;
GO


-- 4. Actores Versátiles
-- Encuentra actores que participaron en películas pertenecientes
-- a por lo menos cinco categorías diferentes.

SELECT
    CONCAT(a.nombre, ' ', a.apellido) AS actor,
    COUNT(DISTINCT pc.id_categoria) AS cantidad_categorias
FROM Actor AS a
INNER JOIN Actor_Pelicula AS ap
    ON a.id_actor = ap.id_actor
INNER JOIN Pelicula_Categoria AS pc
    ON ap.id_pelicula = pc.id_pelicula
GROUP BY
    a.id_actor,
    a.nombre,
    a.apellido
HAVING
    COUNT(DISTINCT pc.id_categoria) >= 5
ORDER BY
    cantidad_categorias DESC,
    actor;
GO


-- 5. Películas Populares vs. No Alquiladas
-- Clasifica las películas según su cantidad de alquileres.
-- El LEFT JOIN permite incluir películas que nunca fueron alquiladas.

SELECT
    p.id_pelicula,
    p.titulo,
    COUNT(a.id_alquiler) AS cantidad_alquileres,
    CASE
        WHEN COUNT(a.id_alquiler) > 30
            THEN 'Alta Demanda'
        WHEN COUNT(a.id_alquiler) BETWEEN 10 AND 30
            THEN 'Demanda Media'
        ELSE
            'Baja Demanda / Sin Alquileres'
    END AS clasificacion_demanda
FROM Pelicula AS p
LEFT JOIN Inventario AS i
    ON p.id_pelicula = i.id_pelicula
LEFT JOIN Alquiler AS a
    ON i.id_inventario = a.id_inventario
GROUP BY
    p.id_pelicula,
    p.titulo
ORDER BY
    cantidad_alquileres DESC,
    p.titulo ASC;
GO