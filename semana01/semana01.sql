-- =============================================================
-- Semana 1 · JOINs, GROUP BY y HAVING
-- Base: pagila  (selector en DBeaver: public@pagila)
--
-- Cómo usar este archivo:
--   1. Escribe tu consulta bajo cada "-- Tu respuesta:".
--   2. Ejecuta solo esa consulta: cursor encima + Ctrl+Enter.
--   3. Compara con el CONTROL. Si no calza, lee la PISTA.
--   4. Las soluciones no están aquí: pídelas solo si de verdad
--      te quedas atascado, mejor pide primero otra pista.
-- =============================================================


-- =============================================================
-- BLOQUE A · INNER JOIN
-- =============================================================

-- 01. Listado de películas con el nombre de su idioma, ordenado por título.
--     PISTA: film.language_id -> language.
--     CONTROL: 1000 filas; la primera es ACADEMY DINOSAUR | English.
--     EXTRA: ¿cuántas películas NO están en inglés? (debería darte 415)
-- Tu respuesta:
select f.film_id, l.language_id, f.title,l."name"
from film f
join language l on l.language_id= f.language_id;




-- 02. Clientes que viven en Chile: nombre, apellido y ciudad.
--     PISTA: customer -> address -> city -> country. Son 3 JOINs.
--     CONTROL: 3 filas (ciudades: Antofagasta, Coquimbo, Rancagua).
-- Tu respuesta:



-- 03. Actores que participan en la película 'ACADEMY DINOSAUR'.
--     PISTA: actor -> film_actor -> film. Los títulos están en MAYÚSCULAS.
--     CONTROL: 10 actores.
-- Tu respuesta:



-- 04. Las 10 películas más arrendadas: título y número de arriendos.
--     PISTA: rental no tiene film_id; pasa por inventory.
--     CONTROL: la primera es CAT CONEHEADS con 123 arriendos.
-- Tu respuesta:



-- 05. Ingresos totales por tienda (según la tienda de la copia arrendada).
--     PISTA: payment -> rental -> inventory (store_id).
--     CONTROL: 2 filas; tienda 1 = 85.765,04 y tienda 2 = 85.197,35.
-- Tu respuesta:



-- =============================================================
-- BLOQUE B · LEFT JOIN y anti-join
-- =============================================================

-- 06. ¿Cuántas películas no tienen ninguna copia en inventario?
--     PISTA: LEFT JOIN + "IS NULL" sobre una columna de la tabla derecha.
--     CONTROL: 42.
-- Tu respuesta:



-- 07. Clientes que nunca han arrendado nada: id, nombre y apellido.
--     CONTROL: 2 filas (customer_id 647 y 978).
-- Tu respuesta:



-- 08. ¿Cuántos arriendos no tienen ningún pago registrado?
--     CONTROL: 749.
-- Tu respuesta:



-- 09. ¿Cuántas tiendas no tienen ningún cliente asignado?
--     CONTROL: 498.
--     REFLEXIÓN: escribe el mismo resultado con NOT EXISTS. ¿Cuál se lee mejor?
-- Tu respuesta:



-- =============================================================
-- BLOQUE C · Self join y FULL JOIN
-- =============================================================

-- 10. Pares de actores que comparten apellido, sin repetir pares
--     (A-B y B-A cuentan una vez) y sin emparejar a alguien consigo mismo.
--     PISTA: actor a1 JOIN actor a2 ... y una condición con actor_id.
--     CONTROL: 108 pares. El primero por apellido es de la familia AKROYD.
-- Tu respuesta:



-- 11. Compara las películas arrendadas en 2024 con las arrendadas en 2025:
--     ¿cuántas se arrendaron en ambos años, cuántas solo en 2024 y cuántas
--     solo en 2025?
--     PISTA: arma dos listas de film_id distintos (una por año), únelas
--     con FULL JOIN y clasifica con CASE según cuál lado viene NULL.
--     Para cada lista puedes usar una subconsulta en el FROM:
--       (SELECT DISTINCT i.film_id FROM rental r JOIN inventory i ...
--        WHERE r.rental_date >= '2024-01-01' AND r.rental_date < '2025-01-01') a
--     CONTROL: ambos 951 · solo 2024: 4 · solo 2025: 3.
-- Tu respuesta:



-- =============================================================
-- BLOQUE D · GROUP BY
-- =============================================================

-- 12. Número de películas por categoría, de mayor a menor.
--     CONTROL: 16 filas; arriba Drama y Music con 152 cada una.
-- Tu respuesta:



-- 13. Por año: cantidad de pagos e ingresos totales.
--     PISTA: extract(year FROM payment_date).
--     CONTROL: 5 filas (2022 a 2026); 2022 = 19.071 pagos y 76.368,29.
-- Tu respuesta:



-- 14. Duración promedio de las películas por clasificación (rating),
--     redondeada a 1 decimal.
--     CONTROL: PG-13 es la más larga, con 120,4 minutos.
-- Tu respuesta:



-- 15. Top 5 clientes por monto total pagado: nombre completo, email y total.
--     PISTA: para el nombre completo, first_name || ' ' || last_name.
--     CONTROL: el primero es KARL SEAL con 358,12.
-- Tu respuesta:



-- 16. Top 10 países por cantidad de arriendos (según el país del cliente).
--     CONTROL: Mexico 11.827, India 4.195, China 3.720 en los tres primeros.
-- Tu respuesta:



-- =============================================================
-- BLOQUE E · HAVING
-- =============================================================

-- 17. Categorías que tienen 150 películas o más.
--     CONTROL: 6 categorías.
-- Tu respuesta:



-- 18. ¿Cuántos clientes tienen más de 80 arriendos?
--     PISTA: agrupa por cliente con HAVING y cuenta el resultado afuera.
--     CONTROL: 63.
-- Tu respuesta:



-- 19. Actores que han participado en más de 35 películas, de mayor a menor.
--     CONTROL: 6 actores; la primera es GINA DEGENERES con 42.
-- Tu respuesta:



-- 20. DESAFÍO. Ingresos de 2025 por tienda y categoría, mostrando solo las
--     combinaciones que superan 2.000.
--     PISTA: payment -> rental -> inventory -> film_category -> category,
--     filtra el año con WHERE y el monto con HAVING.
--     CONTROL: 13 filas; la primera es tienda 1 · Animation · 2.217,00.
--
--     PREGUNTA CLAVE: suma los ingresos de TODAS las combinaciones de 2025
--     (sin el HAVING). Da 62.265,87, pero el ingreso real de 2025 es
--     26.272,82 (ejercicio 13). ¿Por qué? Revisa la sección 7 de la guía
--     y escribe tu explicación en un comentario.
-- Tu respuesta:



-- Tu explicación del ejercicio 20:
--
