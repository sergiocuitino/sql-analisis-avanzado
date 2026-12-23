
WITH ventas_mensuales AS (
SELECT DATE_TRUNC ('month', fecha_pedido)::date AS mes, nombre_categoria,
       SUM(v.cantidad * p.precio_producto) AS total_ventas
	   FROM ventas v
	   JOIN productos p ON p.producto_id = v.producto_id
	   JOIN categoria c ON c.categoria_id = p.categoria_id
	   GROUP BY mes, c.nombre_categoria
),
metricas_ventana AS (
SELECT mes, nombre_categoria, total_ventas,
       RANK() OVER (PARTITION BY mes ORDER BY total_ventas DESC) AS ranking_mensual,
       SUM(total_ventas) OVER (PARTITION BY nombre_categoria ORDER BY mes) AS acumulado,
       AVG(total_ventas) OVER (PARTITION BY nombre_categoria) AS promedio_categoria
	   FROM ventas_mensuales
	   )
SELECT mes, nombre_categoria, total_ventas, ranking_mensual, acumulado,
	   CASE WHEN total_ventas >= promedio_categoria THEN 'Exitoso'
            ELSE 'Bajo el promedio' END    AS desempeno
FROM metricas_ventana
ORDER BY mes, ranking_mensual;

