# Bitácora de incidencias · portafolio-datos

Registro de los problemas que aparecen al trabajar en el proyecto: qué pasó, por qué pasó, cómo se diagnosticó y cómo se resolvió. Sirve para aprender el método de diagnóstico, no solo la solución.

## Sesión 2026-12-25 · Semana 1 (PC Windows)

**Avance**
- Ejercicio 05 mejorado: se quitó el JOIN a `store`, porque `inventory` ya tiene `store_id`.
- Bloque B completo (06 a 09: LEFT JOIN y anti-join) y bloque C completo (10: self join; 11: FULL JOIN con subconsultas y CASE).
- Semana 1: 11 de 20 ejercicios resueltos y comentados.

**Problemas y soluciones**

| Problema | Causa | Solución |
| --- | --- | --- |
| No se entendía para qué sirve el LEFT JOIN | Concepto nuevo | Comparar en Northwind INNER (830 filas) vs LEFT (832) y ver las 2 filas con `NULL` |
| El JOIN a `store` parecía necesario para mostrar la tienda | No se veía que `inventory` ya tiene `store_id` | `SELECT * FROM inventory LIMIT 5` y comparar `i.store_id` con `s.store_id`: son el mismo valor |
| Ej. 08 devolvía 749 filas con `count = 1` | `GROUP BY r.rental_id` crea un grupo por arriendo | Quitar las columnas y el `GROUP BY`: `count(*)` solo da un total |
| Ej. 09 con error de sintaxis | `in null` en vez de `is null` | `IS NULL` (`IN` es para listas y `= NULL` nunca es verdadero) |
| Ej. 10 emparejaba a cada actor consigo mismo | `ON a2.actor_id = a.actor_id` es la diagonal | `ON` con apellido igual `AND a.actor_id < a2.actor_id` (416 → 216 → 108) |
| Ej. 11: `b.film_id` "no existe" | El `AS anio2025` dentro de la subconsulta renombró la columna | Usar el nombre nuevo afuera, o no renombrar adentro |
| Ej. 11: error con un `)` de más | Paréntesis sin pareja después del `ON` | Cada subconsulta se cierra sola: `( ... ) a` |
| Ej. 11: etiquetas del CASE invertidas (sin error visible) | Confusión sobre qué lista es `a` y cuál `b` | `a` = 2024; si `a` viene `NULL`, la película es "solo 2025" |

**Lecciones de SQL de la sesión**
- `LEFT JOIN` conserva todo lo de la tabla del `FROM`; lo que no tiene pareja viene con `NULL`. `LEFT JOIN` + `WHERE ... IS NULL` = "los que no tienen" (anti-join).
- Si una tabla ya trae la columna que necesitas, no hace falta unir con la tabla "dueña" de ese dato.
- `count(*)` sin `GROUP BY` da un total; con `GROUP BY` da un número por grupo.
- DBeaver muestra solo las primeras 200 filas ("200 row(s) fetched"): para saber "cuántos", usar `count(*)`.
- Self join: la misma tabla dos veces con alias distintos. `<>` quita la diagonal; `<` quita además los pares repetidos.
- `DISTINCT` deja cada valor una vez; `count(DISTINCT col)` cuenta valores distintos.
- Una subconsulta en el `FROM` necesita alias, y afuera solo se ven sus columnas con el nombre que salen (los alias internos como `i` o `r` no existen afuera).
- `CASE WHEN ... THEN ... ELSE ... END AS etiqueta` y `GROUP BY etiqueta` sirven para clasificar y contar. Un CASE invertido no da error: siempre comparar con un valor esperado.

**Retroalimentación sobre el material**
- El ejercicio 11 resultó demasiado difícil para la semana 1: combina subconsultas, `DISTINCT`, FULL JOIN y CASE, y la guía no traía un ejemplo de FULL JOIN.
- Se pidió un "recetario": qué patrón de SQL usar según el tipo de pregunta, para tener una forma clara de llegar al resultado.

**Pendientes**
- Bloque D (12 a 16: GROUP BY) y bloque E (17 a 20: HAVING).
- Opcional: la reflexión de NOT EXISTS del ejercicio 09.
- Crear el recetario de patrones SQL y agregar el ejemplo de FULL JOIN a la guía de la semana 1.
- Opcional: limitar PostgreSQL a `127.0.0.1`.

---

## Sesión 2026-12-23 · Semana 1 (PC Windows + laptop Debian)

**Avance**
- GitHub (`yiyo87/portafolio-datos`) quedó como fuente oficial del proyecto; PC y laptop se sincronizan con `git pull` / `git push`.
- Nueva guía `CONFIGURAR-OTRO-EQUIPO.md` (Windows y Debian) y materiales de la semana 1 subidos al repo.
- Laptop con Debian configurada desde cero: Docker Engine, DBeaver, `gh`, repo clonado y verificación de Pagila y Northwind correcta.
- Semana 1: ejercicios 01 (con extra: 415 películas no inglesas), 02, 03, 04 y 05 resueltos y comentados.

**Problemas y soluciones**

| Problema | Causa | Solución |
| --- | --- | --- |
| La guía pedía WSL 2, pero la laptop es Debian | En Linux Docker corre nativo | Docker Engine desde el repositorio oficial de Docker, sin Docker Desktop |
| `failed to connect to the docker API ... no such file or directory` | El servicio de Docker no estaba corriendo | `sudo systemctl enable --now docker.socket docker.service` |
| `.env` con `cambia_esta_clave` | No se editó antes del primer arranque | Editar `.env`, luego `docker compose down -v` y `docker compose up -d` |
| Script de carga sin permiso de ejecución (prevenido) | En Git estaba como 644; en Linux el entrypoint lo habría hecho `source` | `git update-index --chmod=+x docker/init/01-cargar-bases.sh` |
| "No active connection" en DBeaver (laptop) | Script nuevo sin conexión asociada (`<none>`) | Ctrl+9 para la conexión y Ctrl+0 para la base |
| Editor de DBeaver ilegible (fondo oscuro, texto oscuro) | Tema del escritorio mezclado con los colores del tema claro | Preferences → Appearance → Theme Light (o Dark completo) |
| Commits con correo mal escrito (`gmial.com`) | Error de tipeo en `git config` del PC | `git config --global user.email` con el correo correcto |

**Lecciones de SQL de la sesión**
- El `;` termina la consulta: va una sola vez, al final. Uno antes del `ORDER BY` deja la última línea suelta y da error de sintaxis.
- Cada `JOIN` necesita su `ON` con la columna puente; casi siempre es `<tabla_destino>_id`.
- El `WHERE` va después de los `JOIN` y antes de `GROUP BY` / `ORDER BY`. Filtrar en la columna correcta: Chile es un `country`, no una `city`.
- `count(*)` cuenta filas; `sum(columna)` suma valores y necesita una columna. `SUM(*)` no existe.
- No sumar identificadores: `SUM(payment_id)` suma números de folio (1.600 millones); el dinero está en `amount`, de tipo numeric(5,2).
- Unir `payment` con `rental` por `customer_id` multiplica filas (cada pago × cada arriendo del cliente). El puente correcto es `rental_id`.
- Con `count` o `sum` junto a otras columnas hay que usar `GROUP BY`; "las 10 más" se resuelve con `ORDER BY ... DESC` y `LIMIT 10`.

**Pendientes**
- Ejercicio 05: escribir la explicación. Opcional: quitar el JOIN a `store`, porque `inventory` ya tiene `store_id`.
- Ejercicio 04: ajustar la primera línea de la explicación (se agrupa por título y se ordena por el conteo).
- Seguir con la guía (secciones 4 a 6) y el bloque B (ejercicios 06 a 09: LEFT JOIN y anti-join).
- Opcional: limitar PostgreSQL a `127.0.0.1` para que no quede expuesto en redes WiFi públicas.

---

## Sesión 2026-10-13 · Semana 0

**Avance**
- Entorno levantado: PostgreSQL 18.6 en Docker con las bases `pagila`, `northwind` y `practica`.
- Proyecto ubicado en `D:\portafolio-datos`, con el `.env` y una contraseña propia.
- DBeaver conectado; los conteos de verificación de Pagila y Northwind coinciden con lo esperado.
- Repositorio publicado en GitHub (`yiyo87/portafolio-datos`), con la rama `main` enlazada a `origin`.
- Se acordó llevar la bitácora por sesión y no por incidencia (regla agregada a `INSTRUCCIONES-CLAUDE.md`).

**Problemas y soluciones.** Hubo 8 incidencias, todas resueltas; el detalle de cada una está abajo. Las lecciones principales:
- Leer los requisitos del dataset antes de cargarlo (versión de PostgreSQL y extensiones).
- `.env` define la contraseña al primer arranque; `.env.example` es solo la plantilla.
- En DBeaver, revisar siempre la conexión (`<postgres>`) y la base (`public@pagila`) antes de ejecutar.
- Diagnosticar preguntándole a la base: `SELECT version();` y `SELECT datname FROM pg_database;`.
- Alt+X crea una pestaña de resultados por sentencia; revisarlas todas.
- `git remote -v` antes de reintentar un push; `git push -u origin main` la primera vez.

**Pendientes**
- Crear la cuenta en dbdiagram.io (se usa en la semana 6).
- Próxima sesión: semana 1 (19 al 25 de octubre), JOINs, GROUP BY y HAVING sobre Pagila.

### Detalle de incidencias

| # | Fecha | Semana | Incidencia | Estado |
| --- | --- | --- | --- | --- |
| 1 | 2026-10-13 | 0 | Pagila exige PostgreSQL 18 y la extensión `vector` | Resuelta |
| 2 | 2026-10-13 | 0 | "El log de transacciones no está disponible" en DBeaver | Resuelta |
| 3 | 2026-10-13 | 0 | Nunca se definió la contraseña: faltaba el archivo `.env` | Resuelta |
| 4 | 2026-10-13 | 0 | "No active connection" al ejecutar el script | Resuelta |
| 5 | 2026-10-13 | 0 | `relation "actor" does not exist` | Resuelta |
| 6 | 2026-10-13 | 0 | El selector de DBeaver solo mostraba `public` | Resuelta |
| 7 | 2026-10-13 | 0 | Error en el bloque 2 (Northwind) tras cambiar de base | Resuelta |
| 8 | 2026-10-13 | 0 | `git push` no sube: el remoto `origin` quedó con `<tu-usuario>` | Resuelta |

---

## 1. Pagila exige PostgreSQL 18 y la extensión `vector`

**Síntoma.** Al probar la carga de Pagila en PostgreSQL 16 aparecieron dos errores:

```
ERROR:  function uuidv7() does not exist
ERROR:  extension "vector" is not available
```

**Causa.** La versión actual de Pagila usa funciones nuevas de PostgreSQL 18, como `uuidv7()`, y una tabla con el tipo `vector`, que viene de la extensión pgvector. La imagen `postgres:16` no tiene ninguna de las dos cosas.

**Diagnóstico.** Se leyó el README de Pagila, que dice: "Pagila has been tested against PostgreSQL 18 and above". El `Dockerfile` del mismo repositorio instala `postgresql-18-pgvector`.

**Solución.** Se cambió la imagen en `docker-compose.yml` a `pgvector/pgvector:pg18-trixie`, que trae PostgreSQL 18 con pgvector. También se cambió el volumen a `/var/lib/postgresql`, que es la ruta que espera PostgreSQL 18.

**Lección.** Antes de cargar un dataset, lee su README y fíjate en la versión mínima y en las extensiones que pide. Un error `function ... does not exist` o `extension ... is not available` casi siempre significa que el motor es más antiguo de lo necesario o que falta una extensión.

---

## 2. "El log de transacciones no está disponible"

**Síntoma.** Al hacer clic en el recuadro **N/A** de la barra de DBeaver apareció:

```
No conectado a la base de datos
El log de transacciones no está disponible. Conéctese a una base de datos.
```

**Causa.** Fue un error de la instrucción: ese recuadro **N/A** es el monitor de transacciones, no el selector de conexión.

**Solución.** Se cerró el aviso. Los selectores correctos son los dos de la derecha: el del **elefante** (la conexión) y el del **cilindro** (la base y el esquema).

**Lección.** En la barra de DBeaver:

| Control | Para qué sirve |
| --- | --- |
| `Auto` / `N/A` (recuadro blanco) | Modo de transacción y registro de transacciones |
| Elefante + nombre (`postgres`) | Conexión activa del script (atajo **Ctrl+9**) |
| Cilindro + `esquema@base` (`public@pagila`) | Base y esquema activos (atajo **Ctrl+0**) |

---

## 3. Nunca se definió la contraseña: faltaba el archivo `.env`

**Síntoma.** El README decía que la contraseña de DBeaver debía ser la del `.env`, pero nunca se había definido ninguna. Se probó con la contraseña del sistema.

**Causa.** El archivo `.env` no existía, solo `.env.example`. Sin `.env`, Docker Compose no puede leer `POSTGRES_PASSWORD` y no levanta el contenedor:

```
required variable POSTGRES_PASSWORD is missing a value
```

**Diagnóstico.** Se revisó la carpeta del proyecto y solo estaba `.env.example`.

**Solución.**

1. Copiar `.env.example` a `.env`.
2. Cambiar `POSTGRES_PASSWORD` por una contraseña propia.
3. Ejecutar `docker compose up -d` desde `D:\portafolio-datos`.
4. Usar esa misma contraseña en DBeaver.

**Lección.** `.env.example` es una plantilla que se sube a GitHub. `.env` es tu copia local con secretos y nunca se sube. PostgreSQL guarda la contraseña **la primera vez** que arranca con el volumen vacío. Si después la cambias en `.env`, no se actualiza sola: hay que recrear el volumen con `docker compose down -v` y luego `docker compose up -d`.

---

## 4. "No active connection" al ejecutar el script

**Síntoma.**

```
No se puede obtener una sesión
No active connection
```

**Causa.** El script no estaba asociado a ninguna conexión. La pestaña decía `<none> verificacion.sql` y el selector mostraba `< N/A >`.

**Diagnóstico.** El prefijo de la pestaña del editor indica la conexión: `<none>` significa que no hay ninguna.

**Solución.** Hacer doble clic en la conexión `postgres` del panel izquierdo para abrirla, y elegirla en el selector del elefante (**Ctrl+9**). La pestaña pasó a `<postgres> verificacion.sql`.

**Lección.** Antes de ejecutar, revisa el prefijo de la pestaña (`<conexión>`) y el selector `esquema@base`. Ahí está el contexto en que va a correr la consulta.

---

## 5. `relation "actor" does not exist`

**Síntoma.**

```
SQL Error [42P01]: ERROR: relation "actor" does not exist
Position: 85
```

**Causa.** Hubo dos problemas juntos:

1. La conexión apuntaba a la base `postgres` (selector `public@postgres`), que viene vacía. La tabla `actor` está en `pagila`.
2. Se ejecutó con **Ctrl+Enter** con dos sentencias seleccionadas. DBeaver las mandó como una sola consulta: en el log aparecía `SELECT version(); ... SELECT 'actor' ...` en una sola fila.

**Diagnóstico.** El código `42P01` significa "la tabla no existe en esta base". Cuando aparece con una tabla que sabes que existe, lo primero es revisar a qué base estás conectado.

**Solución.** Cambiar a `public@pagila` y ejecutar con **Alt+X** (ejecutar script), que corre cada sentencia por separado.

**Lección.**

| Atajo | Qué ejecuta |
| --- | --- |
| **Ctrl+Enter** | La sentencia donde está el cursor, o la selección como una sola consulta |
| **Alt+X** | Cada sentencia por separado, con una pestaña de resultados por cada una |

---

## 6. El selector de DBeaver solo mostraba `public`

**Síntoma.** Al abrir el selector `public@postgres` solo aparecía el esquema `public`. Parecía que `pagila` y `northwind` no existían.

**Causa.** Por defecto, DBeaver muestra solo la base configurada en la conexión. Las demás bases existían, pero estaban ocultas.

**Diagnóstico.** Se descartaron hipótesis con dos consultas, en vez de adivinar:

```sql
SELECT version();
-- PostgreSQL 18.6 (Debian ...) on x86_64-pc-linux-gnu
-- => es el PostgreSQL de Docker, no uno instalado en Windows

SELECT datname FROM pg_database ORDER BY datname;
-- northwind, pagila, postgres, practica, template0, template1
-- => la carga funcionó; las bases existen
```

| Si `version()` dice... | Significa |
| --- | --- |
| `linux-gnu`, `Debian` | Conectado al contenedor Docker |
| `Visual C++`, `Windows` | Conectado a un PostgreSQL instalado en Windows; hay un conflicto de puerto |

**Solución.** En Editar conexión (**F4**), pestaña **PostgreSQL**, marcar **Show all databases**. Después se pudo elegir `public@pagila`. Con eso, el bloque 1 dio los resultados esperados, por ejemplo New 8.088, Sci-Fi 8.007 y Documentary 7.976 en el top de categorías.

**Lección.** Ante un problema de conexión, pregúntale a la base en vez de confiar en lo que muestra la interfaz. `version()` dice a qué servidor estás conectado y `pg_database` dice qué bases existen.

---

## 7. Error en el bloque 2 (Northwind) tras cambiar de base

**Síntoma.** En el log de ejecución apareció una fila roja con `SELECT 'customers' AS tabla, count(*) ...`, con una duración de 0,002 s.

**Causa.** Esa ejecución ocurrió antes de que el selector quedara en `public@northwind`, cuando todavía estaba en `pagila`. Pagila tiene una tabla `customer` (en singular), pero no `customers`, así que la consulta falla con `relation "customers" does not exist`. Un error de 0,002 s indica que la consulta se rechazó antes de leer datos.

**Evidencia.** Las dos ejecuciones siguientes del mismo bloque, ya con `public@northwind`, aparecen sin error en el log.

**Resolución.** La consulta sí se había ejecutado bien. El resultado no se veía porque había quedado en otra pestaña: al ejecutar con Alt+X una selección de tres sentencias, DBeaver abrió tres pestañas (`Resultados 1`, `Resultados 1 (2)` y `pg_database 1 (3)`), y en pantalla quedó visible la última. En la pestaña **Resultados 1** estaban los conteos esperados: customers 91, employees 9, order_details 2.155, orders 830 y products 77. La fila roja del log correspondía al intento anterior, hecho todavía sobre `pagila`.

**Lección adicional.** Con Alt+X, cada sentencia genera su propia pestaña de resultados, y DBeaver muestra la última. Antes de concluir que algo falló, revisa todas las pestañas de resultados.

**Lección.** Cuando una consulta falla y la siguiente funciona, revisa la hora de cada fila del log. A menudo el error corresponde a un intento anterior, hecho con un contexto distinto (otra base u otro esquema).

---

## 8. `git push` no sube: el remoto `origin` quedó con `<tu-usuario>`

**Síntoma.** Al seguir los pasos del README para subir el repositorio aparecieron dos errores:

```
it : No se puede procesar la transformación del argumento del parámetro 'test'...
error: remote origin already exists.
```

**Causa.** Hubo tres cosas encadenadas:

1. En un intento se escribió `it remote add ...` en lugar de `git remote add ...`. En PowerShell, `It` es un comando de Pester, el módulo de pruebas, y por eso apareció ese error extraño.
2. En un intento anterior, el comando `git remote add origin` se ejecutó copiado literalmente del README, con el texto `<tu-usuario>` sin reemplazar. Git guardó esa URL inválida como `origin`.
3. Por eso, al reintentar con el usuario correcto, Git respondió `remote origin already exists`: el nombre `origin` ya estaba ocupado por la URL mala.

**Diagnóstico.** Se leyó la configuración del repositorio en `.git/config`:

```
[remote "origin"]
    url = https://github.com/<tu-usuario>/portafolio-datos.git
```

También se confirmó que el commit `Semana 0: entorno PostgreSQL con Pagila y Northwind` ya existía. Por eso `git commit` decía `nothing to commit, working tree clean`, lo que no es un error. Y se confirmó que `.env` no está en el commit, que es lo correcto.

**Solución.** No hay que volver a hacer `git init` ni otro commit. Basta con corregir la URL del remoto y subir:

```
git remote set-url origin https://github.com/yiyo87/portafolio-datos.git
git remote -v
git push -u origin main
```

**Segundo tropiezo.** Después de corregir la URL, `git push` respondió:

```
fatal: The current branch main has no upstream branch.
```

El `git push -u origin main` original se había cancelado con Ctrl+C, así que la rama local `main` nunca quedó enlazada con la rama remota. Se resolvió ejecutando `git push -u origin main`. Desde entonces basta con `git push`.

**Verificación.** El commit local y el remoto coinciden (`6a2487f`), y la configuración muestra `branch "main"` enlazada a `origin`.

**Lección.**

| Comando | Para qué sirve |
| --- | --- |
| `git push -u origin main` | Primer push de una rama: la sube y la enlaza con el remoto (`-u` = upstream) |
| `git remote -v` | Ver a qué URL apunta cada remoto. Es lo primero que conviene revisar ante un error de push |
| `git remote add <nombre> <url>` | Crear un remoto nuevo. Falla si el nombre ya existe |
| `git remote set-url <nombre> <url>` | Corregir la URL de un remoto existente |
| `git init` sobre un repo existente | Responde `Reinitialized existing Git repository` y no borra nada |

En los README, el texto entre `< >` es un marcador que hay que reemplazar antes de ejecutar el comando.

---

## Checklist rápido: "mi consulta no funciona en DBeaver"

1. ¿La pestaña dice `<postgres>` y no `<none>`?
2. ¿El selector dice la base correcta (`public@pagila` o `public@northwind`)?
3. ¿Docker está arriba? Ejecuta `docker compose ps` y busca `pg-practica` con estado `Up (healthy)`.
4. ¿Estás en el servidor correcto? Ejecuta `SELECT version();` y busca `linux-gnu`.
5. ¿La base existe? Ejecuta `SELECT datname FROM pg_database;`.
6. ¿Ejecutaste varias sentencias con Ctrl+Enter? Usa Alt+X.
7. ¿La contraseña falla? Debe ser la del `.env`. Si la cambiaste después del primer arranque, ejecuta `docker compose down -v` y luego `docker compose up -d`.
