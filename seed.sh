#!/bin/sh
set -eu

root_dir=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
mysql_root_password=root
playground_password=playground
source_database=shop
target_database=shop_dst

usage() {
  echo "usage: ./seed.sh mysql|postgres|mongo|all" >&2
  exit 1
}

ensure_mysql_target() {
  docker compose exec -T mysql mysql -uroot -p"$mysql_root_password" -e \
    "CREATE DATABASE IF NOT EXISTS ${target_database}; GRANT ALL ON ${target_database}.* TO 'playground'@'%';"
}

seed_mysql() {
  docker compose exec -T mysql mysql -uroot -p"$mysql_root_password" -e \
    "DROP DATABASE IF EXISTS ${source_database}; CREATE DATABASE ${source_database}; GRANT ALL ON ${source_database}.* TO 'playground'@'%';"
  ensure_mysql_target
  docker compose exec -T mysql mysql -uroot -p"$mysql_root_password" \
    <"$root_dir/seed/mysql/01-shop.sql"
}

ensure_postgres_target() {
  exists=$(docker compose exec -T postgres psql -U postgres -d postgres -Atqc \
    "SELECT 1 FROM pg_database WHERE datname = '${target_database}';")
  if [ "$exists" = "1" ]; then
    return
  fi
  docker compose exec -T postgres psql -U postgres -d postgres -v ON_ERROR_STOP=1 -c \
    "CREATE DATABASE ${target_database};"
}

seed_postgres() {
  docker compose exec -T postgres psql -U postgres -d postgres -v ON_ERROR_STOP=1 -c \
    "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '${source_database}' AND pid <> pg_backend_pid();"
  docker compose exec -T postgres psql -U postgres -d postgres -v ON_ERROR_STOP=1 -c \
    "DROP DATABASE IF EXISTS ${source_database};"
  docker compose exec -T postgres psql -U postgres -d postgres -v ON_ERROR_STOP=1 -c \
    "CREATE DATABASE ${source_database};"
  ensure_postgres_target
  # Init seed also creates shop_dst; skip that line so an existing target is left alone.
  grep -v '^CREATE DATABASE shop_dst;$' "$root_dir/seed/postgres/01-shop.sql" |
    docker compose exec -T postgres psql -U postgres -d "$source_database" -v ON_ERROR_STOP=1
}

seed_mongo() {
  docker compose exec -T mongo mongosh --quiet \
    --username playground --password "$playground_password" --authenticationDatabase admin \
    --eval "db.getSiblingDB('${source_database}').dropDatabase()"
  docker compose exec -T mongo mongosh --quiet \
    --username playground --password "$playground_password" --authenticationDatabase admin \
    <"$root_dir/seed/mongo/01-shop.js"
}

seed_one() {
  case "$1" in
    mysql) seed_mysql ;;
    postgres) seed_postgres ;;
    mongo) seed_mongo ;;
    *) usage ;;
  esac
  echo "seeded $1"
}

case "${1:-}" in
  all)
    seed_one mysql
    seed_one postgres
    seed_one mongo
    ;;
  mysql|postgres|mongo)
    seed_one "$1"
    ;;
  *)
    usage
    ;;
esac
