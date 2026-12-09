# MySQL local con Docker Compose

Esta configuración levanta MySQL 8.0 para el desarrollo local de la aplicación legacy. Mantiene compatibilidad con PHP 5.6.30 usando `utf8mb3`, `utf8_unicode_ci` y `mysql_native_password`.

## Requisitos

- Docker Engine y Docker Compose.
- La red externa `tupi-legacy-network` debe existir. Normalmente la crea el Compose de la aplicación PHP.
- Un archivo `.env` local con las contraseñas. Está excluido de Git; no guardar credenciales en este README.
- El respaldo opcional debe estar en `backups/legacy.bkp.sql`. El archivo está excluido de Git por su tamaño.

Como referencia, `.env` debe definir:

```dotenv
MYSQL_ROOT_PASSWORD=<contraseña-local-de-root>
MYSQL_DATABASE=tupisa-local
MYSQL_APP_USER=user
MYSQL_APP_PASSWORD=<contraseña-local-de-la-aplicacion>
MYSQL_TIMEZONE=America/Asuncion
```

Reemplazá los valores entre `<...>` por valores locales antes de levantar el servicio. `MYSQL_ROOT_PASSWORD` y `MYSQL_APP_PASSWORD` son obligatorios; las otras variables tienen valores predeterminados en `compose.yml`.

## Primer inicio

Desde esta carpeta:

```bash
docker compose config -q
sudo docker compose up -d
sudo docker compose ps
```

Para seguir el arranque y la importación:

```bash
sudo docker compose logs -f mysql
```

El respaldo puede tardar en importarse. `Ctrl+C` deja de mostrar los logs, pero no detiene el contenedor.

En un volumen vacío, MySQL ejecuta `init-user.sh`, que crea el usuario de aplicación con permisos `SELECT`, `UPDATE` y `DELETE` sobre `MYSQL_DATABASE`, y elimina `dev`@`%`. Después, si existe `backups/legacy.bkp.sql`, lo importa en esa base.

Si el respaldo no existe, se muestra una advertencia y MySQL continúa sin importar tablas. El directorio `backups/` se monta como carpeta para que su ausencia no impida iniciar el contenedor.

## Persistencia y reinicios

Los datos se guardan en el volumen Docker `tupisa-mysql-data`. Los scripts de inicialización solo se ejecutan cuando MySQL inicializa un volumen vacío:

- `sudo docker compose stop` y `sudo docker compose start` detienen y reinician el contenedor conservando los datos.
- `sudo docker compose down` elimina el contenedor y la red predeterminada del proyecto, pero conserva el volumen.
- Agregar el respaldo o cambiar las credenciales después de inicializar el volumen no vuelve a ejecutar los scripts automáticamente.

No uses `docker compose down -v` salvo que quieras eliminar el volumen y perder todos los datos. Para una nueva importación desde cero se necesita inicializar un volumen vacío; verificá primero que el respaldo esté disponible.

## Conexión

- Desde el host: `127.0.0.1:3306`.
- Desde otro contenedor conectado a `tupi-legacy-network`: host `tupi-mysql`, puerto `3306`.
- Base de datos, usuario y contraseña: los valores configurados en `.env`.
