#!/bin/sh
set -eu

mysql_root_password=root
playground_password=playground
target_database=shop_dst

usage() {
  echo "usage: ./reset-target.sh mysql|postgres|mongo" >&2
  exit 1
}

reset_mysql() {
  docker compose exec -T mysql mysql -uroot -p"$mysql_root_password" -e \
    "DROP DATABASE IF EXISTS ${target_database}; CREATE DATABASE ${target_database}; GRANT ALL ON ${target_database}.* TO 'playground'@'%';"
}

reset_postgres() {
  docker compose exec -T postgres psql -U postgres -d postgres -v ON_ERROR_STOP=1 -c \
    "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '${target_database}' AND pid <> pg_backend_pid();"
  docker compose exec -T postgres psql -U postgres -d postgres -v ON_ERROR_STOP=1 -c \
    "DROP DATABASE IF EXISTS ${target_database};"
  docker compose exec -T postgres psql -U postgres -d postgres -v ON_ERROR_STOP=1 -c \
    "CREATE DATABASE ${target_database};"
}

reset_mongo() {
  docker compose exec -T mongo mongosh --quiet \
    --username playground --password "$playground_password" --authenticationDatabase admin \
    --eval "db.getSiblingDB('${target_database}').dropDatabase()"
}

case "${1:-}" in
  mysql) reset_mysql ;;
  postgres) reset_postgres ;;
  mongo) reset_mongo ;;
  *) usage ;;
esac
