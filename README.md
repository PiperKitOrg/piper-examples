# Piper playground

A small Docker stack for trying Piper's six cross-dialect directions. Each engine starts with the same shop (4 customers, 5 orders, 8 line items) and an empty `shop_dst` database for the destination.

Download a Piper binary from the site, then either put it on your `PATH` or run it as `./piper` from the run folder.

## Start

```bash
docker compose up -d
```

Init scripts run only on the first start. To load the seed again, `docker compose down -v` and start over.

## Directions

| Folder | Source | Target |
| --- | --- | --- |
| `runs/mysql-to-postgres` | MySQL `shop` | Postgres `shop_dst` |
| `runs/postgres-to-mysql` | Postgres `shop` | MySQL `shop_dst` |
| `runs/postgres-to-mongo` | Postgres `shop` | MongoDB `shop_dst` |
| `runs/mongo-to-postgres` | MongoDB `shop` | Postgres `shop_dst` |
| `runs/mysql-to-mongo` | MySQL `shop` | MongoDB `shop_dst` |
| `runs/mongo-to-mysql` | MongoDB `shop` | MySQL `shop_dst` |

## Walkthrough

```bash
cd runs/mysql-to-postgres
piper inspect
piper plan
piper execute
```

Piper reads `PIPER_SOURCE_URL` and `PIPER_TARGET_URL` from that folder's `.env`.

The shop includes foreign keys, identity keys, a JSON profile, an order status enum, and a generated line total, so plan and doctor have something real to report.

## Run another direction

`shop_dst` is one database per engine, shared by every direction that writes to that engine. Empty it before reusing it:

```bash
./reset-target.sh postgres
./reset-target.sh mysql
./reset-target.sh mongo
```

On Windows, from the unzipped folder:

```powershell
docker compose exec -T mysql mysql -uroot -proot -e "DROP DATABASE IF EXISTS shop_dst; CREATE DATABASE shop_dst; GRANT ALL ON shop_dst.* TO 'playground'@'%';"
docker compose exec -T postgres psql -U postgres -d postgres -c "DROP DATABASE IF EXISTS shop_dst;"
docker compose exec -T postgres psql -U postgres -d postgres -c "CREATE DATABASE shop_dst;"
docker compose exec -T mongo mongosh --quiet --username playground --password playground --authenticationDatabase admin --eval "db.getSiblingDB('shop_dst').dropDatabase()"
```

Postgres refuses `DROP DATABASE` while a session is still connected. Stop Piper, then drop it again.

## Connections

| Engine | URL |
| --- | --- |
| MySQL source | `mysql://playground:playground@127.0.0.1:3306/shop?sslmode=disable` |
| MySQL target | `mysql://playground:playground@127.0.0.1:3306/shop_dst?sslmode=disable` |
| Postgres source | `postgres://postgres:playground@127.0.0.1:5432/shop?sslmode=disable` |
| Postgres target | `postgres://postgres:playground@127.0.0.1:5432/shop_dst?sslmode=disable` |
| MongoDB source | `mongodb://playground:playground@127.0.0.1:27017/shop?authSource=admin&sslmode=disable` |
| MongoDB target | `mongodb://playground:playground@127.0.0.1:27017/shop_dst?authSource=admin&sslmode=disable` |
