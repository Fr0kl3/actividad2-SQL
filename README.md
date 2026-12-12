# actividad2-SQL: Hardening de PostgreSQL y MySQL con Python

Laboratorio de la **Actividad 2** de *Seguridad en Bases de Datos, Blockchain y Big Data* (Grado en Ciberseguridad). Partiendo de un entorno deliberadamente inseguro, se endurecen PostgreSQL 15 y MySQL 8 con Docker Compose y una aplicación Python 3.11.

> **Aviso:** proyecto exclusivamente educativo. Los payloads y scripts de ataque deben ejecutarse solo contra tu propio laboratorio. No los uses contra sistemas de terceros.

## Qué se implementa

| Fase | Contenido |
|---|---|
| F0-F2 | Baseline inseguro (`trust`, root sin contraseña, puertos publicados, SQL concatenado), reconocimiento con Nmap y explotación controlada |
| F3 | Consultas parametrizadas, secretos en `.env`, usuarios de aplicación con mínimo privilegio, sin `ports:` en las BBDD |
| F4 | Auditoría (pgaudit, general/slow log de MySQL) y TLS con CA local |
| F5 | Cifrado en reposo de una columna con `pgcrypto` |
| Volumen | Bot de ataque (`bot.py`, `bot_mysql.py`) con 25 payloads SQLi y 2000 intentos |
| F6 | Backups y restauración (`pg_dump`/`mysqldump`) |

## Estructura

```text
actividad2-SQL/
├── docker-compose.yml
├── Dockerfile.pg              # postgres:15 + pgaudit
├── .env.example               # plantilla de variables (el .env real no se versiona)
├── init_postgres.sh           # crea el rol de aplicación desde variables de entorno
├── init_postgres.sql          # tabla, datos, pgcrypto, permisos
├── init_mysql.sql             # tabla, datos, REVOKE/GRANT mínimo
├── mysql/conf.d/audit.cnf     # general log y slow log
├── certs/                     # CA y certificados (ignorado por Git)
└── app/
    ├── vulnerable.py          # versión insegura (solo laboratorio)
    ├── seguro.py              # consultas parametrizadas + TLS
    ├── bot.py                 # prueba de volumen contra PostgreSQL
    ├── bot_mysql.py           # prueba de volumen contra MySQL
    ├── sqli_payloads.txt      # 25 payloads
    └── requirements.txt
```

## Requisitos

- Docker y Docker Compose v2
- OpenSSL
- Opcional: Nmap y un cliente `psql`/`mysql` para el reconocimiento

## Puesta en marcha

1. **Variables de entorno**

   ```bash
   cp .env.example .env
   ```

   Edita `.env` y define contraseñas propias y distintas para cada variable:

   ```env
   POSTGRES_PASSWORD=
   MYSQL_ROOT_PASSWORD=
   PG_APP_USER=appuser
   PG_APP_PASS=
   MY_APP_USER=app
   MY_APP_PASS=
   ```

2. **Certificados TLS (CA local autofirmada)**

   ```bash
   mkdir -p certs && cd certs
   openssl req -x509 -nodes -newkey rsa:2048 -keyout ca.key -out ca.crt -days 365 -subj "/CN=LabCA"

   openssl req -new -nodes -newkey rsa:2048 -keyout pg.key -out pg.csr -subj "/CN=postgres"
   openssl x509 -req -in pg.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out pg.crt -days 365

   openssl req -new -nodes -newkey rsa:2048 -keyout my.key -out my.csr -subj "/CN=mysql"
   openssl x509 -req -in my.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out my.crt -days 365

   sudo chown 999:999 pg.key my.key
   chmod 600 pg.key my.key && chmod 644 *.crt
   cd ..
   ```

   PostgreSQL no arranca si la clave privada tiene permisos abiertos o no pertenece a su usuario.

3. **Levantar el entorno**

   ```bash
   docker compose up -d --build postgres mysql
   docker compose ps
   ```

   Los scripts de `docker-entrypoint-initdb.d` solo se ejecutan con el volumen vacío. Para reiniciar desde cero:

   ```bash
   docker compose down -v
   ```

4. **Ejecutar la aplicación segura**

   ```bash
   docker compose run --rm app sh -c "pip install -q -r requirements.txt && python seguro.py"
   ```

## Pruebas

### Superficie y permisos

```bash
docker compose ps                                  # sin puertos publicados
nc -zv localhost 5432; nc -zv localhost 3306       # deben fallar
docker compose exec postgres psql -U postgres -c "\du"
docker compose exec -e MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql mysql -uroot -e "SHOW GRANTS FOR 'app'@'%';"
docker compose exec postgres psql -U appuser -h localhost -d postgres -c "DROP TABLE usuarios;"   # permission denied
```

### Auditoría

```bash
docker compose logs postgres | grep -E "AUDIT|connection"
docker compose exec mysql tail -n 20 /var/lib/mysql/general.log
```

### TLS

```bash
docker compose exec postgres psql "host=postgres user=appuser dbname=postgres sslmode=require" \
  -c "SELECT ssl, version, cipher FROM pg_stat_ssl WHERE pid = pg_backend_pid();"
docker compose exec -e MYSQL_PWD="$MY_APP_PASS" mysql mysql -uapp tienda --ssl-mode=REQUIRED \
  -e "SHOW SESSION STATUS LIKE 'Ssl_version';"
```

### Cifrado en reposo

```bash
docker compose exec postgres psql -U postgres -c "SELECT id, nombre, email, email_enc FROM usuarios;"
```

### Volumen de ataques

El bot lanza cada payload `REP` veces (por defecto 80, es decir, 25 x 80 = 2000 intentos) con `W` hilos concurrentes. Clasifica el resultado en `fuga`, `sin_datos`, `rechazado_validacion` o `error:<tipo>` y compara el número de filas antes y después.

```bash
# Solo parametrización (sin regex)
docker compose run --rm -e VALIDAR=0 app sh -c "python bot.py"

# Regex + parametrización
docker compose run --rm -e VALIDAR=1 app sh -c "python bot.py"

# MySQL
docker compose run --rm -e VALIDAR=0 app sh -c "python bot_mysql.py"
```

Resultado esperado: `fuga` = 0 y el mismo número de filas antes y después.

### Backups

```bash
docker compose exec postgres pg_dump -U postgres -F c -f /tmp/backup_pg.dump postgres
docker compose exec -e MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql mysqldump -uroot tienda > backup_mysql.sql
```

## Notas de seguridad

- `.env`, `certs/` y los volcados de backup deben estar en `.gitignore`. Si una credencial llegó a Git alguna vez, considérala comprometida y cámbiala.
- El general log de MySQL registra el texto de todas las consultas. Úsalo solo en laboratorio.
- La clave de `pgcrypto` del ejemplo es de demostración. En un entorno real debe provenir de un gestor de secretos o un KMS.
- La tabla `usuarios` contiene contraseñas de ejemplo en claro. Es una limitación del laboratorio, no una práctica recomendable.
- Los certificados autofirmados son solo para pruebas.
- Ni PostgreSQL ni MySQL bloquean cuentas por intentos fallidos repetidos. Haría falta un control adicional (fail2ban, proxy o límites por rol).

## Autor

Enrique Cisneros Castillo, Grado en Ciberseguridad.
