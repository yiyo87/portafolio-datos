# Trabajar el proyecto en más de un equipo (PC y laptop)

GitHub es la fuente oficial del proyecto. El PC y la laptop son dos copias que se sincronizan con `git pull` y `git push`. Si un equipo se pierde o se formatea, no se pierde nada que se haya subido.

| Equipo | Sistema | Docker | Carpeta del proyecto |
| --- | --- | --- | --- |
| PC | Windows | Docker Desktop | `D:\portafolio-datos` |
| Laptop | Debian Linux | Docker Engine (sin Docker Desktop ni WSL) | La que elijas, por ejemplo `~/proyectos/portafolio-datos` |

## Qué viaja por GitHub y qué no

| Elemento | ¿Se sincroniza por GitHub? | Nota |
| --- | --- | --- |
| Scripts `.sql`, README, bitácora, `docker-compose.yml` | Sí | Es el trabajo que importa |
| `.env` (contraseña de PostgreSQL) | **No** | Cada equipo tiene el suyo; está en `.gitignore` |
| La base de datos (tablas, datos que crees practicando) | **No** | Cada equipo tiene su propio contenedor y volumen |
| CSV en la carpeta `csv/` | **No** | Se vuelven a descargar en cada equipo (semana 5) |

**Regla práctica:** todo lo que hagas en la base debe quedar escrito en un `.sql` del repo. Así puedes reconstruirlo en cualquier equipo ejecutando el script.

---

## 1A. Herramientas en Debian (laptop)

En Linux, Docker corre directamente sobre el sistema, así que no hacen falta WSL 2 ni Docker Desktop. Se instala **Docker Engine** desde el repositorio oficial de Docker, que soporta Debian 13 (Trixie) y Debian 12 (Bookworm). Revisa tu versión con `cat /etc/os-release`.

**a) Git y utilidades**

```bash
sudo apt update
sudo apt install -y git ca-certificates curl
```

**b) Docker Engine con el plugin de Compose**

Si alguna vez instalaste Docker desde los paquetes de Debian, quita primero los paquetes que entran en conflicto. Es normal que apt diga que no hay ninguno instalado:

```bash
sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-doc podman-docker containerd runc | cut -f1)
```

Agrega el repositorio oficial de Docker e instala:

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

**c) Usar Docker sin `sudo`.** Agrega tu usuario al grupo `docker`:

```bash
sudo usermod -aG docker $USER
```

**Cierra la sesión y vuelve a entrar**, o reinicia, para que el cambio de grupo se aplique. Después verifica:

```bash
docker run --rm hello-world
docker compose version
```

En Debian el servicio de Docker queda habilitado al arrancar el sistema. Gracias a `restart: unless-stopped`, PostgreSQL se levanta solo cada vez que prendas la laptop.

**d) DBeaver Community.** El paquete `.deb` oficial trae su propio Java, así que no hay que instalar nada más:

```bash
curl -fL -o /tmp/dbeaver-ce.deb https://dbeaver.io/files/dbeaver-ce_latest_amd64.deb
sudo apt install -y /tmp/dbeaver-ce.deb
```

Otra opción es instalarlo con Flatpak: `flatpak install flathub io.dbeaver.DBeaverCommunity`.

---

## 1B. Herramientas en Windows (PC)

El PC ya las tiene instaladas. Esto queda como referencia por si configuras otro equipo con Windows.

| Herramienta | Instalación con winget (PowerShell) |
| --- | --- |
| Git for Windows | `winget install -e --id Git.Git` |
| Docker Desktop | `winget install -e --id Docker.DockerDesktop` |
| DBeaver Community | `winget install -e --id DBeaver.DBeaver.Community` |

Docker Desktop en Windows necesita la virtualización activada en la BIOS y WSL 2 (`wsl --install` en PowerShell como administrador).

---

## 2. Primera configuración del proyecto (una vez por equipo)

Los comandos de esta sección son para **Debian**. Al final de cada paso está el equivalente en Windows.

**a) Identificarte en Git.** Usa el mismo correo de tu cuenta de GitHub, así los commits quedan asociados a tu perfil:

```bash
git config --global user.name "rodrigo"
git config --global user.email "EL_CORREO_DE_TU_CUENTA_GITHUB"
git config --global init.defaultBranch main
```

Reemplaza el correo por el real antes de ejecutar. Como ya aprendimos con `<tu-usuario>`, los marcadores se reemplazan siempre. En Windows es igual.

**b) Clonar el repositorio:**

```bash
mkdir -p ~/proyectos
cd ~/proyectos
git clone https://github.com/yiyo87/portafolio-datos.git
cd portafolio-datos
```

Para hacer push desde Linux, GitHub no acepta tu contraseña normal. Tienes dos alternativas:

- **Más simple:** instala la CLI de GitHub (`sudo apt install -y gh`) y ejecuta `gh auth login`. Elige GitHub.com → HTTPS → "Login with a web browser". Desde ahí, `git push` funciona sin pedir nada más.
- **Alternativa:** configura una llave SSH y clona con `git@github.com:yiyo87/portafolio-datos.git`.

**c) Crear el `.env`** con la contraseña de PostgreSQL de este equipo:

```bash
cp .env.example .env
nano .env
```

Cambia `cambia_esta_clave`, guarda con `Ctrl+O` y sal con `Ctrl+X`. Puede ser distinta a la del PC. En Windows: `copy .env.example .env` y `notepad .env`.

**d) Levantar PostgreSQL.** La primera vez descarga la imagen y carga Pagila y Northwind, unos 2 minutos:

```bash
docker compose up -d
docker compose logs -f postgres
```

Espera `>> Listo: bases practica, pagila y northwind disponibles` y sal con `Ctrl+C`. En Windows los comandos son los mismos.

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

## 3. Rutina de cada sesión de estudio (igual en ambos equipos)

**Al empezar**, en la carpeta del proyecto:

```bash
git pull
docker compose up -d
```

`git pull` trae lo que subiste desde el otro equipo. `docker compose up -d` asegura que PostgreSQL esté arriba; si ya lo estaba, no hace nada.

**Al terminar:**

```bash
git add .
git commit -m "Semana X: lo que avanzaste"
git push
```

**Regla de oro:** no cambies de equipo sin hacer `push` en el que dejas y `pull` en el que tomas. Si editas el mismo archivo en los dos equipos sin sincronizar, Git te pedirá resolver un conflicto.

---

## 4. Problemas comunes

| Síntoma | Equipo | Causa probable | Qué hacer |
| --- | --- | --- | --- |
| `permission denied while trying to connect to the Docker daemon socket` | Debian | Tu usuario aún no está en el grupo `docker`, o no cerraste sesión después de agregarlo | `sudo usermod -aG docker $USER`, luego cerrar sesión y volver a entrar |
| `Cannot connect to the Docker daemon` | Debian | El servicio está detenido | `sudo systemctl enable --now docker` |
| `port is already allocated` | Ambos | Otro PostgreSQL usa el 5432 (en Debian, uno instalado con apt) | En Debian: `sudo systemctl disable --now postgresql`. O cambiar a `PG_PORT=5433` en `.env` y usar 5433 en DBeaver |
| `required variable POSTGRES_PASSWORD is missing` | Ambos | Falta el `.env` | Repetir el paso 2c |
| `password authentication failed` | Ambos | La contraseña cambió después del primer arranque | `docker compose down -v` y luego `docker compose up -d` (recarga los datos de ejemplo) |
| `Authentication failed` al hacer `git push` | Debian | GitHub no acepta contraseñas | `gh auth login` (paso 2b) |
| `git pull` dice que hay cambios locales sin guardar | Ambos | Editaste en este equipo sin hacer commit | `git add .` y `git commit`; luego `git pull` |
| Docker no arranca: "virtualization" o "WSL" | Windows | Virtualización apagada o WSL desactualizado | Activar la virtualización en la BIOS; `wsl --update` |
