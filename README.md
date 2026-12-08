# Gallinero

App web (solo móvil) para llevar el día a día de las gallinas: ración, agua,
rotación de suplementos, limpieza con alertas, controles, observaciones y
cierre del día con huevos. Calcula consumo y gasto semanal/mensual, % de
postura y costo por huevo y por maple.

Rails 8.1 · Ruby 4.0 · SQLite · Hotwire (Turbo + Stimulus) · sin build de JS/CSS.

## Pantallas

- **Hoy**: ración del día (gallinas × gramos ÷ 1000, ajustable a mano), costo,
  agua, suplementos con grilla de rotación de 7 días, limpieza/parcela con
  contador de días y alertas, controles, observaciones y cierre del día
  (huevos mañana + tarde). Con las flechas se navega a días anteriores para
  corregir o cargar algo atrasado.
- **Historial**: rotación de suplementos de 14 días y lista de días.
- **Resumen**: semana y mes: kilos, gasto, huevos, maples, % de postura,
  costo por huevo y por maple. Las flechas recorren semanas anteriores.
- **Ajustes**: gallinas, gramos por gallina, precio por kilo, huevos por maple;
  y las listas de suplementos, tareas de limpieza (con su frecuencia en días) y
  controles.

## Cómo calcula

- Cada día guarda su propia copia de gallinas, gramos y precio. Cambiar los
  parámetros afecta al día de hoy (si no está cerrado) y a los siguientes;
  los días anteriores no cambian.
- Un día existe recién cuando se carga algo en él (mirar no lo crea).
- Ración y gasto suman todos los días registrados del período.
- Postura = huevos ÷ gallinas, y costo por huevo = gasto ÷ huevos, solo con
  días cerrados.
- Las alertas de limpieza aparecen cuando falta 1 día, cuando ya toca o se pasó
  de la frecuencia, y cuando nunca se registró.
- Si se quita un suplemento/tarea que ya tiene historial, queda archivado (se
  puede reactivar) para no perder la rotación.

## Desarrollo

```bash
bundle install
bin/rails db:prepare
OWNER_EMAIL=yo@ejemplo.com OWNER_PASSWORD=unaclave bin/rails db:seed owner
bin/rails server
```

Tests: `bin/rails test`.

La zona horaria por defecto es `America/Montevideo` (variable `APP_TIME_ZONE`).

## Deploy en Fly.io

La base SQLite vive en un volumen, así que se usa una sola máquina.

```bash
fly launch --copy-config --no-deploy        # elegí un nombre de app único
fly volumes create gallinero_data --size 1 --region gru
fly secrets set SECRET_KEY_BASE=$(bin/rails secret) OWNER_EMAIL=yo@ejemplo.com OWNER_PASSWORD=unaclave
fly deploy
```

Al arrancar, la app aplica `OWNER_EMAIL`/`OWNER_PASSWORD`: para cambiar la
contraseña alcanza con `fly secrets set OWNER_PASSWORD=...` (reinicia la app).
En el teléfono: abrir la URL y “Agregar a pantalla de inicio” para usarla como
app.

Backup de la base:

```bash
fly ssh sftp get /rails/storage/production.sqlite3 backup.sqlite3
```
