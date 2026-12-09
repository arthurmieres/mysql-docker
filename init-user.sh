docker_process_sql <<EOSQL
CREATE USER IF NOT EXISTS '${MYSQL_APP_USER}'@'%' IDENTIFIED BY '${MYSQL_APP_PASSWORD}';
ALTER USER '${MYSQL_APP_USER}'@'%' IDENTIFIED BY '${MYSQL_APP_PASSWORD}';
REVOKE ALL PRIVILEGES, GRANT OPTION FROM '${MYSQL_APP_USER}'@'%';
GRANT SELECT, UPDATE, DELETE ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_APP_USER}'@'%';
DROP USER IF EXISTS 'dev'@'%';
EOSQL

if [ -f /backups/legacy.bkp.sql ]; then
  echo "Importando /backups/legacy.bkp.sql en ${MYSQL_DATABASE}; esto puede demorar."
  docker_process_sql --database="${MYSQL_DATABASE}" < /backups/legacy.bkp.sql
else
  echo "ADVERTENCIA: no se encontró /backups/legacy.bkp.sql; se omite la importación." >&2
fi
