# FERRAMAS

Sistema e-commerce y gestión operativa para ferretería, implementado con una arquitectura desacoplada compuesta por una **API REST en Spring Boot (Java 17)**, un **frontend web / BFF en Django (Python 3)** y persistencia en **MySQL 8** (más SQLite local en Django para sesiones y carrito temporal).

---

## Arquitectura y Estructura del Repositorio

```text
FERRAMAS/
├── ferramas-api/                  # Backend REST (Java 17 + Spring Boot 3.5.3 + JPA/Hibernate)
│   ├── src/main/java/com/ferramas/
│   │   ├── despacho/              # Gestión de despachos y entregas
│   │   ├── detallepedido/         # Líneas de detalle de pedidos
│   │   ├── inventario/            # Stock por sucursal y producto
│   │   ├── marca/                 # Catálogo de marcas
│   │   ├── pago/                  # Registro y confirmación de pagos
│   │   ├── pedido/                # Gestión de órdenes de compra
│   │   ├── producto/              # Catálogo de productos
│   │   ├── sucursal/              # Sucursales de la ferretería
│   │   └── usuario/               # Usuarios y roles del sistema
│   ├── src/main/resources/application.properties
│   └── src/test/java/             # Pruebas unitarias y de controladores (JUnit 5 + Mockito)
├── ferremas-master/               # Frontend Web / BFF (Python + Django 4.1.2)
│   ├── Ferremas/                  # Configuración del proyecto Django (settings.py, urls.py)
│   ├── web/                       # Vistas, modelos de carrito, migraciones, Templates y estáticos
│   ├── manage.py
│   └── requirements.txt
├── documentacion/                 # Colección Postman, plan de pruebas y evidencias
└── SQLFINAL_bd_ferramassql.sql    # Script SQL de datos semilla (sucursales, marcas, productos, usuarios, etc.)
```

---

## Stack Tecnológico y Requisitos

- **Backend API (`ferramas-api`):** Java 17, Maven Wrapper (`./mvnw` / `mvnw.cmd`), Spring Boot `3.5.3`, Spring Data JPA, `mysql-connector-j`, SpringDoc OpenAPI (`2.2.0`).
- **Frontend Web (`ferremas-master`):** Python 3, Django `4.1.2`, `requests`, `bcrypt`, Bootstrap 5 y JavaScript vanilla.
- **Base de Datos:**
  - **MySQL 8:** base de datos principal de negocio (`ferramas_db`).
  - **SQLite 3:** base local de Django (`db.sqlite3`) para sesiones y carrito de compras (`web.Producto`).

---

## Base de Datos (`ferramas_db`)

La base de datos MySQL almacena 9 entidades de negocio mapeadas por JPA en `ferramas-api`:
`sucursal`, `marca`, `producto`, `usuario`, `pedido`, `detallepedido`, `pago`, `despacho`, `inventario`.

### Configuración de conexión
Definida en `ferramas-api/src/main/resources/application.properties`:
- **URL:** `jdbc:mysql://localhost:3307/ferramas_db?useSSL=false&serverTimezone=UTC`
- **Usuario:** `root` (sin contraseña por defecto)
- **DDL:** `spring.jpa.hibernate.ddl-auto=none`

### Inicialización de esquema y carga de datos
`SQLFINAL_bd_ferramassql.sql` contiene la limpieza y los `INSERT` iniciales (no incluye sentencias `CREATE TABLE`). En una base de datos vacía:
1. Crear la base de datos `ferramas_db` en MySQL (puerto `3307`; en Linux/Docker iniciar MySQL con `--lower-case-table-names=1` para compatibilidad con el script SQL).
2. Arrancar `ferramas-api` la primera vez con `--spring.jpa.hibernate.ddl-auto=update` para generar las tablas desde las entidades JPA.
3. Cargar los datos iniciales:
   ```bash
   mysql --default-character-set=utf8mb4 -h 127.0.0.1 -P 3307 -u root ferramas_db < SQLFINAL_bd_ferramassql.sql
   ```

---

## Puesta en Marcha Local

### 1. Levantar la API Backend (`ferramas-api`)
Por defecto corre en el puerto `8090` (configurable mediante la variable de entorno `SERVER_PORT`):

```bash
cd ferramas-api
./mvnw spring-boot:run
```

Si es la primera ejecución sobre una base vacía:
```bash
./mvnw spring-boot:run -Dspring-boot.run.arguments="--spring.jpa.hibernate.ddl-auto=update"
```

- **URL base API:** `http://localhost:8090/api`
- **Documentación Swagger UI:** `http://localhost:8090/swagger-ui.html`

### 2. Levantar el Frontend Django (`ferremas-master`)
```bash
cd ferremas-master
python3 -m venv venv
source venv/bin/activate        # En Windows: venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate

export FERRAMAS_API_URL=http://localhost:8090/api
python manage.py runserver 0.0.0.0:8100
```

- **URL Web:** `http://localhost:8100/`

---

## Endpoints y Rutas Principales

### API REST (`ferramas-api`)
Todos los recursos exponen operaciones CRUD (`GET`, `GET /{id}`, `POST`, `PUT /{id}`, `DELETE /{id}`):

| Recurso | Endpoint base |
| :--- | :--- |
| Productos | `/api/productos` |
| Marcas | `/api/marcas` |
| Sucursales | `/api/sucursales` |
| Inventario | `/api/inventario` |
| Usuarios | `/api/usuarios` |
| Pedidos | `/api/pedidos` |
| Detalle de pedidos | `/api/detalles` |
| Pagos | `/api/pagos` |
| Despachos | `/api/despachos` |

### Vistas Web (`ferremas-master`)
- **Públicas / Cliente:** `/`, `/catalogo/`, `/carrito/`, `/contacto/`, `/login/`, `/registro/`, `/mis-pedidos/`, `/api/sugerencias/`.
- **Operación por rol:** `/vendedor/`, `/bodeguero/`, `/bodeguero/actualizar-stock/`, `/contador/`, `/administrador/`, `/panel/listar-usuarios/`, `/panel/crear-usuario/`.

---

## Usuarios de Prueba (`SQLFINAL_bd_ferramassql.sql`)

| Rol | Usuario | Contraseña |
| :--- | :--- | :--- |
| Cliente | `cliente` | `cliente123` |
| Administrador | `admin` | `22.222.222-2` |
| Vendedor | `vendedor` | `vendedor123` |
| Bodeguero | `bodeguero` | `bodega123` |
| Contador | `contador` | `contador123` |

*(Nota: el usuario `admin` tiene `cambio_password = TRUE` en el seed inicial, por lo que al iniciar sesión solicita actualizar su contraseña).*

---

## Pruebas Automatizadas

### Backend (`ferramas-api`)
Incluye pruebas unitarias y de controladores con JUnit 5 y Mockito (`PagoServiceTest`, `UsuarioServiceTest`, `InventarioServiceTest`, `PedidoServiceTest`, `PagoControllerTest`):
```bash
cd ferramas-api
./mvnw test
```

### Frontend (`ferremas-master`)
Incluye pruebas de vistas, roles y lógica de carrito en `web/tests.py`:
```bash
cd ferremas-master
python manage.py test web -v 2
```

### Colección Postman
En `documentacion/API_Ferramas_Prubas_Automatizadas.postman_collection.json` se encuentra la colección de pruebas automatizadas para los endpoints de la API.

---

## Despliegue en la Nube (Supabase + Render + Vercel - Plan Free)

1. **Supabase (Base de datos PostgreSQL):**
   - Crea un proyecto en Supabase y ejecuta [SQLFINAL_bd_ferramassql_postgres.sql](SQLFINAL_bd_ferramassql_postgres.sql) en el **SQL Editor** para crear las tablas de negocio y cargar los datos iniciales.
   - Copia la cadena de conexión del **Session Pooler (IPv4)** de Supabase (puerto `5432`, usuario `postgres.<project-ref>`).

2. **Render (Backend `ferramas-api` con Docker):**
   - Crea un Web Service apuntando a este repositorio (o usa el Blueprint `render.yaml`, `rootDir: ferramas-api`, `runtime: docker`).
   - Variables de entorno en Render:
     - `SPRING_DATASOURCE_URL=jdbc:postgresql://<host-pooler>.pooler.supabase.com:5432/postgres?sslmode=require`
     - `SPRING_DATASOURCE_USERNAME=postgres.<project-ref>`
     - `SPRING_DATASOURCE_PASSWORD=<tu-password-supabase>`
     - `JPA_DDL_AUTO=update`
     - `DB_MAX_POOL_SIZE=5`

3. **Vercel (Frontend `ferremas-master`):**
   - Importa el repositorio en Vercel estableciendo **Root Directory** en `ferremas-master`.
   - Variables de entorno en Vercel:
     - `DJANGO_SECRET_KEY=<clave-segura>`
     - `DJANGO_DEBUG=False`
     - `DJANGO_ALLOWED_HOSTS=.vercel.app`
     - `DJANGO_CSRF_TRUSTED_ORIGINS=https://*.vercel.app`
     - `FERRAMAS_API_URL=https://<tu-servicio>.onrender.com/api`
     - `FERRAMAS_API_TIMEOUT=30`
     - `DATABASE_URL=postgresql://postgres.<project-ref>:<password>@<host-pooler>.pooler.supabase.com:5432/postgres?sslmode=require`
   - Antes o después del primer deploy, ejecuta las migraciones de Django (`django_session` y `web_producto`) apuntando a `DATABASE_URL`:
     ```bash
     DATABASE_URL="postgresql://..." python manage.py migrate
     ```
