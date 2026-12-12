clear
export BK_PASS='CambiaEstaClaveBackup2025'
set -o pipefail
D=backups; mkdir -p $D
O="-aes-256-cbc -pbkdf2 -iter 100000"
step(){ m="$1"; shift; if "$@" >/dev/null 2>&1; then echo "[OK]    $m"; else echo "[FALLO] $m"; fi; }

dump_pg(){ docker compose exec -T postgres pg_dump -U postgres --inserts -d postgres | openssl enc $O -salt -pass env:BK_PASS -out $D/f_pg.sql.enc; }
dump_my(){ docker compose exec -T mysql sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysqldump -uroot --single-transaction tienda' | openssl enc $O -salt -pass env:BK_PASS -out $D/f_my.sql.enc; }
hash_(){ sha256sum $D/f_$1.sql.enc > $D/f_$1.sql.enc.sha256; }
check(){ sha256sum -c $D/f_$1.sql.enc.sha256; }
dec(){ openssl enc -d $O -in $D/f_$1.sql.enc -out $D/f_$1.sql.dec -pass env:BK_PASS; }
badkey(){ ! openssl enc -d $O -in $D/f_$1.sql.enc -out /dev/null -pass pass:mala; }
rest_pg(){ docker compose exec -T postgres psql -U postgres -d postgres -c "DROP DATABASE IF EXISTS postgres_restore" -c "CREATE DATABASE postgres_restore" && docker compose exec -T postgres psql -q -U postgres -d postgres_restore -v ON_ERROR_STOP=1 < $D/f_pg.sql.dec; }
rest_my(){ docker compose exec -T mysql sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -e "DROP DATABASE IF EXISTS tienda_restore; CREATE DATABASE tienda_restore;"' && docker compose exec -T mysql sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot tienda_restore' < $D/f_my.sql.dec; }
hpg(){ docker compose exec -T postgres psql -U postgres -At -d "$1" -c "SELECT count(*)||' filas, md5='||md5(string_agg(t::text,'|' ORDER BY id)) FROM usuarios t"; }
hmy(){ docker compose exec -T mysql sh -c "MYSQL_PWD=\"\$MYSQL_ROOT_PASSWORD\" mysql -uroot -N -B $1 -e \"SET SESSION group_concat_max_len=100000; SELECT CONCAT(COUNT(*),' filas, md5=',MD5(GROUP_CONCAT(CONCAT_WS('|',id,nombre,email,password) ORDER BY id SEPARATOR ';'))) FROM usuarios;\"" 2>/dev/null; }

echo "===== PRUEBA DE BACKUP, CIFRADO Y RESTAURACION ($(date '+%d/%m/%Y %H:%M')) ====="
echo; echo "--- POSTGRESQL ---"
step "Volcado de la BBDD y cifrado AES-256 con contrasena" dump_pg
step "Hash SHA-256 del backup cifrado calculado" hash_ pg
echo "        sha256: $(cut -c1-32 $D/f_pg.sql.enc.sha256)..."
step "El fichero cifrado no contiene texto legible (0 INSERT)" bash -c "! grep -q 'INSERT INTO' $D/f_pg.sql.enc"
step "Integridad del backup cifrado verificada (SHA-256)" check pg
step "Descifrado con la contrasena correcta" dec pg
step "Descifrado con contrasena incorrecta rechazado" badkey pg
step "Restauracion en postgres_restore" rest_pg
A=$(hpg postgres); B=$(hpg postgres_restore)
echo "        origen   : $A"; echo "        restaurada: $B"
[ -n "$A" ] && [ "$A" = "$B" ] && echo "[OK]    Integridad: conteo y md5 coinciden" || echo "[FALLO] Integridad: no coinciden"

echo; echo "--- MYSQL ---"
step "Volcado de la BBDD y cifrado AES-256 con contrasena" dump_my
step "Hash SHA-256 del backup cifrado calculado" hash_ my
echo "        sha256: $(cut -c1-32 $D/f_my.sql.enc.sha256)..."
step "El fichero cifrado no contiene texto legible (0 INSERT)" bash -c "! grep -q 'INSERT INTO' $D/f_my.sql.enc"
step "Integridad del backup cifrado verificada (SHA-256)" check my
step "Descifrado con la contrasena correcta" dec my
step "Descifrado con contrasena incorrecta rechazado" badkey my
step "Restauracion en tienda_restore" rest_my
A=$(hmy tienda); B=$(hmy tienda_restore)
echo "        origen   : $A"; echo "        restaurada: $B"
[ -n "$A" ] && [ "$A" = "$B" ] && echo "[OK]    Integridad: conteo y md5 coinciden" || echo "[FALLO] Integridad: no coinciden"
