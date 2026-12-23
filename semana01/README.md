# Semana 1 · JOINs, GROUP BY y HAVING (19–25 oct)

**Objetivo:** combinar tablas con JOIN y resumir datos con GROUP BY y HAVING, hasta resolver preguntas de negocio sobre Pagila sin mirar soluciones.

**Entregable:** `semana01.sql` con los 20 ejercicios resueltos y comentados.

| Momento | Duración | Qué haces |
| --- | --- | --- |
| Noche 1 | 1–1,5 h | Leer las secciones 1 a 3 de esta guía y probar los ejemplos en **Northwind** |
| Noche 2 | 1–1,5 h | Leer las secciones 4 a 6 y probar sus ejemplos en **Northwind** |
| Fin de semana | 3–4 h | Resolver los 20 ejercicios de `semana01.sql` en **Pagila** |

Los ejemplos usan Northwind a propósito, para que los ejercicios en Pagila los resuelvas tú.

---

## 1. Mapa de Pagila (lo que vas a usar esta semana)

```
country ─< city ─< address ─< customer ─< rental >─ inventory >─ film ─< film_actor >─ actor
                                  │          │           │         │
                                  │          └─< payment │         ├─< film_category >─ category
                                  │                      │         └── language
                                  └── store ─────────────┘
```

`A ─< B` significa "un registro de A tiene muchos de B". La clave para unir dos tablas es la columna que comparten, por ejemplo `customer.address_id = address.address_id`.

| Tabla | Qué representa | Claves para unir |
| --- | --- | --- |
| `rental` | Un arriendo | `customer_id`, `inventory_id`, `staff_id` |
| `payment` | Un pago de un arriendo | `rental_id`, `customer_id` |
| `inventory` | Una copia física de una película en una tienda | `film_id`, `store_id` |
| `film` | Una película (título, duración, clasificación) | `film_id`, `language_id` |
| `film_category` | Relación película ↔ categoría | `film_id`, `category_id` |
| `customer` | Un cliente | `customer_id`, `address_id`, `store_id` |

Tres cosas propias de esta versión de Pagila:

- Hay 500 tiendas, pero solo 2 tienen clientes e inventario.
- Una película puede tener **varias categorías**. Esto importa en el ejercicio 20.
- `payment` es una tabla particionada por mes, pero se consulta como cualquier otra.

---

## 2. INNER JOIN: solo lo que calza en ambos lados

```sql
-- Pedidos con el nombre de su cliente
SELECT o.order_id, c.company_name, o.order_date
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id;
```

- `JOIN` es lo mismo que `INNER JOIN`.
- Usa alias cortos (`o`, `c`) y prefija siempre las columnas (`c.company_name`). Así evitas errores de ambigüedad cuando dos tablas tienen columnas con el mismo nombre.
- Para cruzar más de dos tablas, encadena un JOIN por cada salto del mapa.

---

## 3. LEFT JOIN: todo lo de la izquierda, calce o no

```sql
-- Clientes que nunca han hecho un pedido (anti-join)
SELECT c.company_name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;
```

Cuando una fila de la izquierda no tiene pareja, las columnas de la derecha llegan como `NULL`. Filtrar por `IS NULL` deja justamente "los que no tienen". Este patrón aparece mucho en entrevistas.

**Trampa típica:** si pones una condición sobre la tabla derecha en el `WHERE` (`WHERE o.order_date > '1997-01-01'`), el LEFT JOIN se convierte en un INNER JOIN, porque las filas con `NULL` no la cumplen. Si quieres filtrar la tabla derecha sin perder filas de la izquierda, pon esa condición en el `ON`.

**FULL JOIN** conserva las filas sin pareja de **ambos** lados. Sirve para comparar dos conjuntos: qué está solo en A, qué está solo en B y qué está en los dos.

---

## 4. Self join: una tabla unida consigo misma

```sql
-- Cada empleado con su jefe (reports_to apunta a otro empleado)
SELECT e.first_name || ' ' || e.last_name AS empleado,
       j.first_name || ' ' || j.last_name AS jefe
FROM employees e
LEFT JOIN employees j ON j.employee_id = e.reports_to;
```

La misma tabla aparece dos veces con alias distintos, como si fueran dos tablas. Para formar **pares** sin repetir (A-B y B-A) ni emparejar una fila consigo misma, se agrega una condición como `a.id < b.id`.

---

## 5. GROUP BY: de muchas filas a una por grupo

```sql
SELECT cat.category_name,
       count(*)                          AS productos,
       round(avg(p.unit_price)::numeric, 2) AS precio_promedio
FROM products p
JOIN categories cat ON cat.category_id = p.category_id
GROUP BY cat.category_name
ORDER BY productos DESC;
```

- **Regla de oro:** toda columna del `SELECT` que no esté dentro de una función de agregación (`count`, `sum`, `avg`, `min`, `max`) debe ir en el `GROUP BY`.
- `count(*)` cuenta filas. `count(columna)` cuenta solo los valores **no nulos**. Con LEFT JOIN la diferencia importa:

```sql
SELECT c.company_name,
       count(*)          AS con_asterisco,  -- da 1 aunque no tenga pedidos
       count(o.order_id) AS con_columna     -- da 0, que es lo correcto
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.company_name;
```

---

## 6. HAVING: filtrar grupos, no filas

```sql
-- Países con más de 50 pedidos
SELECT c.country, count(*) AS pedidos
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.country
HAVING count(*) > 50
ORDER BY pedidos DESC;
```

| Cláusula | Filtra | Cuándo se aplica |
| --- | --- | --- |
| `WHERE` | Filas individuales | Antes de agrupar |
| `HAVING` | Grupos | Después de agrupar; puede usar `count`, `sum`, etc. |

Orden en que PostgreSQL procesa una consulta: `FROM/JOIN → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT`. Por eso no puedes usar en el `WHERE` un alias definido en el `SELECT`.

---

## 7. El error más caro de los JOIN: multiplicar filas

Si unes una tabla con otra que tiene **varias** filas por cada fila de la primera, las filas se duplican, y cualquier `sum` sobre ellas queda inflado. Por ejemplo, un pago unido a una película que tiene 3 categorías aparece 3 veces. Antes de sumar, pregúntate: "después de este JOIN, ¿cada fila sigue siendo un pago?". El ejercicio 20 está hecho para que lo veas con números reales.

---

## Cómo trabajar los ejercicios

1. Lee la pregunta y escribe la consulta sin mirar la pista.
2. Si te trabas más de 10 minutos, lee la pista.
3. Compara con el **control**: número de filas o primer valor esperado.
4. Si no calza, revisa con el checklist de la bitácora y, si sigues trabado, pídeme otra pista antes que la solución.
5. Deja un comentario breve sobre lo que aprendiste en los ejercicios que te costaron.
