# Trabajar el proyecto en más de un equipo (PC y laptop)

GitHub es la fuente oficial del proyecto. El PC y la laptop son dos copias que se sincronizan con `git pull` y `git push`. Si un equipo se pierde o se formatea, no se pierde nada que se haya subido.

## Qué viaja por GitHub y qué no

| Elemento | ¿Se sincroniza por GitHub? | Nota |
| --- | --- | --- |
| Scripts `.sql`, README, bitácora, `docker-compose.yml` | Sí | Es el trabajo que importa |
| `.env` (contraseña de PostgreSQL) | **No** | Cada equipo tiene el suyo; está en `.gitignore` |
| La base de datos (tablas, datos que crees practicando) | **No** | Cada equipo tiene su propio contenedor y volumen |
| CSV en la carpeta `csv/` | **No** | Se vuelven a descargar en cada equipo (semana 5) |

**Regla práctica:** todo lo que hagas en la base debe quedar escrito en un `.sql` del repo. Así puedes reconstruirlo en cualquier equipo ejecutando el script.

---

## 1. Herramientas que necesita el equipo

| Herramienta | Para qué | Instalación con winget (PowerShell) |
| --- | --- | --- |
| Git for Windows | Clonar, hacer commit, push y pull | `winget install -e --id Git.Git` |
| Docker Desktop | Correr PostgreSQL en un contenedor | `winget install -e --id Docker.DockerDesktop` |
| DBeaver Community | Cliente SQL | `winget install -e --id DBeaver.DBeaver.Community` |
| VS Code (opcional) | Editar los `.md` y `.sql` fuera de DBeaver | `winget install -e --id Microsoft.VisualStudioCode` |

También puedes descargarlas de sus sitios oficiales: [git-scm.com](https://git-scm.com/), [docker.com](https://www.docker.com/products/docker-desktop/) y [dbeaver.io](https://dbeaver.io/download/).

**Requisitos de Docker Desktop en Windows:**

- Windows 10 u 11 de 64 bits, actualizado.
- **Virtualización activada en la BIOS/UEFI.** Puedes revisarlo en el Administrador de tareas → Rendimiento → CPU → "Virtualización: Habilitado".
- **WSL 2.** Si Docker lo pide durante la instalación, abre PowerShell como administrador, ejecuta `wsl --install` y reinicia.
- 8 GB de RAM como mínimo recomendado y unos 5 GB libres en disco.

Después de instalar, abre Docker Desktop una vez y espera a que diga que el motor está corriendo.

---

## 2. Primera configuración (una sola vez por equipo)

Abre PowerShell y ejecuta lo siguiente.

**a) Identificarte en Git.** Usa el mismo correo de tu cuenta de GitHub, así los commits quedan asociados a tu perfil:

```powershell
git config --global user.name "rodrigo"
git config --global user.email "EL_CORREO_DE_TU_CUENTA_GITHUB"
```

Reemplaza el correo por el real antes de ejecutar. Como ya aprendimos con `<tu-usuario>`, los marcadores se reemplazan siempre.

**b) Clonar el repositorio** en la carpeta que prefieras. El ejemplo usa `C:\Proyectos`:

```powershell
mkdir C:\Proyectos
cd C:\Proyectos
git clone https://github.com/yiyo87/portafolio-datos.git
cd portafolio-datos
```

La primera vez que hagas push desde este equipo se abrirá el navegador para iniciar sesión en GitHub.

**c) Crear el `.env`** y definir la contraseña de PostgreSQL de este equipo:

```powershell
copy .env.example .env
notepad .env
```

Cambia `cambia_esta_clave` y guarda. Puede ser distinta a la del PC.

**d) Levantar PostgreSQL.** La primera vez descarga la imagen y carga Pagila y Northwind, unos 2 minutos:

```powershell
docker compose up -d
docker compose logs -f postgres
```

Espera `>> Listo: bases practica, pagila y northwind disponibles` y sal con `Ctrl+C`.

**e) Conectar DBeaver:** Nueva conexión → PostgreSQL.

| Campo | Valor |
| --- | --- |
| Host | `localhost` |
| Puerto | `5432` |
| Base de datos | `pagila` |
| Usuario | `postgres` |
| Contraseña | la del `.env` de este equipo |
| Pestaña PostgreSQL | marcar **Show all databases** |

**f) Verificar** ejecutando `semana00/verificacion.sql` con **Alt+X**. Los conteos deben calzar con los comentarios (51805 arriendos, 830 pedidos, etc.).

---

## 3. Rutina de cada sesión de estudio

**Al empezar**, en la carpeta del proyecto:

```powershell
git pull
docker compose up -d
```

`git pull` trae lo que subiste desde el otro equipo. `docker compose up -d` asegura que PostgreSQL esté arriba; si ya lo estaba, no hace nada.

**Al terminar:**

```powershell
git add .
git commit -m "Semana X: lo que avanzaste"
git push
```

**Regla de oro:** no cambies de equipo sin hacer `push` en el que dejas y `pull` en el que tomas. Si editas el mismo archivo en los dos equipos sin sincronizar, Git te pedirá resolver un conflicto.

---

## 4. Problemas comunes

| Síntoma | Causa probable | Qué hacer |
| --- | --- | --- |
| Docker no arranca: "virtualization" o "WSL" | Virtualización apagada o WSL desactualizado | Activar la virtualización en la BIOS; ejecutar `wsl --update` |
| `port is already allocated` | Hay otro PostgreSQL usando el 5432 | `PG_PORT=5433` en `.env`, `docker compose up -d` y puerto 5433 en DBeaver |
| `required variable POSTGRES_PASSWORD is missing` | Falta el `.env` | Repetir el paso 2c |
| `password authentication failed` | La contraseña cambió después del primer arranque | `docker compose down -v` y luego `docker compose up -d` (recarga los datos de ejemplo) |
| `git pull` dice que hay cambios locales sin guardar | Editaste en este equipo sin hacer commit | Hacer `git add .` y `git commit` primero; luego `git pull` |
| `bad interpreter: ^M` en el log de Docker | Saltos de línea de Windows en el script | No debería pasar gracias a `.gitattributes`. Si pasa, reclona el repo |
