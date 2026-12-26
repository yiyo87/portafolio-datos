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
--		en este caso lo que me di cuenta que antes no lo sabia era lo del orden 
-- 		dentro del selecto van las columnas que quieres mostrar
--  	juego la tabla raiz de donde quieres mostrar en este caso es como saca la informacion
--		desde la tabla film y para eso tambien utiliza la informacion de la tabla
--		languaje con la condicion de que language_id de la tabla language sea
-- 		igual al language_id de la tabla film
-- 		para terminar ordenandolo por titulo o en este caso alfabeticamente
--		tambien entendi que el ; es para el final de la consulta
-- Tu respuesta:
select f.title,l.name
from film f
join language l on l.language_id= f.language_id
order by f.title;

-- en este caso se uso el count para poder contar todo lo de las  tablas
-- tanto para film f como tambien language y se uso la misma condicion 
-- join language l on l.language_id= f.language_id
select count(*)
from film f
join language l on l.language_id= f.language_id
where l.name <> 'English'; 

-- 02. Clientes que viven en Chile: nombre, apellido y ciudad.
--     PISTA: customer -> address -> city -> country. Son 3 JOINs.
--     CONTROL: 3 filas (ciudades: Antofagasta, Coquimbo, Rancagua).
-- Tu respuesta:
select c.first_name, c.last_name, c2.city  
from customer c
join address a on a.address_id = c.address_id
join city c2 on c2.city_id = a.city_id
join country c3 on c3.country_id = c2.country_id 
where c3.country = 'Chile';
-- "EXPLICACION DEL EJERCICIO"
-- select con las columnas primer nombre, apellido y ciudad
-- desde la tabla de cliente hacemos match entre direcion, ciudad y pais 
-- con las columnas que tengan similitud de _id
-- se selecciona en este caso solo los clientes esten en chile con el where
-- las condiciones en este caso siempre se hace apuntando a la columna que se compartan entre tablas


-- 03. Actores que participan en la película 'ACADEMY DINOSAUR'.
--     PISTA: actor -> film_actor -> film. Los títulos están en MAYÚSCULAS.
--     CONTROL: 10 actores.
-- Tu respuesta:
-- "EXPLICACION DEL EJERCICIO"
select a.first_name, a.last_name, f. title 
from actor a
join film_actor fa  on fa.actor_id =a.actor_id
join film f on f.film_id = fa.film_id
where f.title ='ACADEMY DINOSAUR';
-- unn poco mas acostumbrado al hecho de el orden en que se hacen la conexiones
-- y lo que se quiere mostrar donde si se tiene que tener claro de donde 
-- obtengo esa informacion


-- 04. Las 10 películas más arrendadas: título y número de arriendos.
--     PISTA: rental no tiene film_id; pasa por inventory.
--     CONTROL: la primera es CAT CONEHEADS con 123 arriendos.
-- Tu respuesta:
-- "EXPLICACION DEL EJERCICIO"
select f.title, count(*)
from film f
join inventory i on i.film_id = f.film_id
join rental r on r.inventory_id = i.inventory_id
group by f.title
order by count(*) desc 
limit 10;
-- en este caso se tenia que ordenar tanto por titulo de la pelicula como
-- por numero de arriendos 
-- agrupamos por titulo
-- y ordenamos por el conteo desc con un limete de 10


-- 05. Ingresos totales por tienda (según la tienda de la copia arrendada).
--     PISTA: payment -> rental -> inventory (store_id).
--     CONTROL: 2 filas; tienda 1 = 85.765,04 y tienda 2 = 85.197,35.
-- Tu respuesta:
-- "EXPLICACION DEL EJERCICIO"
select i.store_id, SUM(p.amount)
from payment p
join rental r on r.rental_id =p.rental_id
join inventory i on i.inventory_id =r.inventory_id
group by i.store_id 
order by SUM(p.amount);
-- de hecho ya me paso el error de los join en este caso si bien no me da error 
-- pero si saco la linea de join store no me deja correr el script me sale error
-- por fin lo arregle y entendi un poco mejor la idea, ya el hecho de dentro 
-- de los joins si hago mencion a la tabla ya puedo ocupar sus columnnas 
-- como vemos dentro del join de inventario jago mencion a la tabla
-- y muestro la tabla dentro del select y lo agrupo en el group by
-- ojo con el contenido de las tablas que se relacionan para entender mejor 
-- como manejar la informacion.

-- algo tambien que aprendi es que el join es para mostrar lo que esta unido
-- dentro de diferentes tablas 


-- =============================================================
-- BLOQUE B · LEFT JOIN y anti-join
-- =============================================================

-- 06. ¿Cuántas películas no tienen ninguna copia en inventario?
--     PISTA: LEFT JOIN + "IS NULL" sobre una columna de la tabla derecha.
--     CONTROL: 42.
-- Tu respuesta:
-- "EXPLICACION DEL EJERCICIO"
select count(*) 
from film f
left join inventory i on i.film_id = f.film_id
where i.inventory_id is null;

-- parecido al join pero siempre se aplica en este caso el null sobre
-- la columna de la tabla derecha en este caso para inventario
-- el left join si tiene relacion entre tablas y columnas pero es para mostrar
-- lo campos que no tienen nada
-- me dio 42.



-- 07. Clientes que nunca han arrendado nada: id, nombre y apellido.
--     CONTROL: 2 filas (customer_id 647 y 978).
-- Tu respuesta:
-- "EXPLICACION DEL EJERCICIO"
select c.customer_id, c.first_name, c.last_name
from customer c
left join rental r on r.customer_id =c.customer_id
where r.rental_id is null;

-- esta vez se me hizo un poco mas facil resolver el ejercicio 
-- ya que tambien tengo los que hemos estado resolviendo asi que tambien me guio
-- para poder resolverlos.

-- 08. ¿Cuántos arriendos no tienen ningún pago registrado?
--     CONTROL: 749.
-- Tu respuesta:
-- "EXPLICACION DEL EJERCICIO"
select count(*)
from rental r
left join payment p on p.rental_id = r.rental_id
where p.payment_id is null;
-- aqui es como el ejercicio numero 1 del join 
-- me dio 749


-- 09. ¿Cuántas tiendas no tienen ningún cliente asignado?
--     CONTROL: 498.
--     REFLEXIÓN: escribe el mismo resultado con NOT EXISTS. ¿Cuál se lee mejor?
-- Tu respuesta:
-- "EXPLICACION DEL EJERCICIO"
select count(*)
from store s
left join customer c on c.store_id = s.store_id
where c.customer_id is null;
-- ojo con las designaciones de los comandos ya que por ejemplo estaba 
-- escribiendo in null en vez de is null;
-- se me hace mas facil buscar de esta forma la verdad


-- =============================================================
-- BLOQUE C · Self join y FULL JOIN
-- =============================================================

-- 10. Pares de actores que comparten apellido, sin repetir pares
--     (A-B y B-A cuentan una vez) y sin emparejar a alguien consigo mismo.
--     PISTA: actor a1 JOIN actor a2 ... y una condición con actor_id.
--     CONTROL: 108 pares. El primero por apellido es de la familia AKROYD.
-- Tu respuesta:
select 	a.first_name 	|| ' ' || a.last_name as actor1,
		a2.first_name   || ' ' || a2.last_name as actor2  
from actor a
join actor a2 	on a2.last_name = a.last_name
				and a.actor_id < a2.actor_id 
order by a.last_name;
-- me cuesta entender la logica de lo que pide el ejercicio me costo desarrollarlo
-- o puede que la pregunta sea muy tecnica para el tipo de resultado que se espera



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
select distinct i.film_id as anio2024
from inventory i 
join rental r on r.inventory_id =i.inventory_id
where r.rental_date >= '2024-01-01' and r.rental_date < '2025-01-01';

select distinct i.film_id as anio2025
from inventory i 
join rental r on r.inventory_id =i.inventory_id
where r.rental_date >= '2025-01-01' and r.rental_date < '2026-01-01';

select case when a.film_id is null then 'solo 2025'
			when b.film_id is null then 'solo 2024'
			else 'ambos' end as grupo,
		count (*) as peliculas
from (select distinct i.film_id
		from inventory i 
		join rental r on r.inventory_id =i.inventory_id
		where r.rental_date >= '2024-01-01' and r.rental_date < '2025-01-01')a
full join 	
		(select distinct i.film_id
		from inventory i 
		join rental r on r.inventory_id =i.inventory_id
		where r.rental_date >= '2025-01-01' and r.rental_date < '2026-01-01')b
	on b.film_id = a.film_id
group by grupo
order by grupo;
-- no entendi casi nada de lo que hice dentro del ejercicio me costo mucho por el hecho de no tener
-- una forma clara y concida de lo que tenia que hacer para poder eejcutar el codigo
-- lo que podria mejorar de los ejercicios es como existe una forma de escribir codigo
-- en base a tipo de preguntas es como decir esto tiene una receta 
-- ejecutala de esta forma para poder llegar al resultado esperado
-- y por sobre todo preguntas muy rebuscadas  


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
