# Piper playground

This folder is a tiny local lab for Piper. You get three databases (MySQL, PostgreSQL, MongoDB), a small sample shop in each, and six ready-made migration setups so you can try copying data from one engine to another without wiring anything yourself.

## What you need

[Docker Compose](https://docs.docker.com/compose/), and that’s it. This playground ships with a Piper binary under `bin/` for your OS/platform — use that, or put `piper` on your `PATH` if you already have one.

## First-time permissions

Downloads and fresh checkouts often land without execute bits (and macOS may quarantine the binary). Do this once from the playground root before you start.

**Shell scripts** (`seed.sh`, `reset-target.sh`) — macOS / Linux:

```bash
chmod +x seed.sh reset-target.sh
```

If you skip that and see `permission denied: ./reset-target.sh`, that’s the fix. On Windows, run them with Git Bash or WSL the same way, or call `sh seed.sh …` / `sh reset-target.sh …`.

**Piper binary**

- **macOS** — if Gatekeeper blocks it (“cannot be opened because it is from an unidentified developer” / quarantine):

  ```bash
  xattr -d com.apple.quarantine bin/piper
  chmod +x bin/piper   # only if needed
  ```

- **Linux** — usually fine; if `Permission denied`:

  ```bash
  chmod +x bin/piper
  ```

- **Windows** — use `bin\piper.exe`. If SmartScreen or Defender asks, confirm you want to run it.

Quick sanity check from the playground root:

```bash
bin/piper --help
```

(On Windows: `bin\piper.exe --help`.)

## What’s in this folder

| Path | What it’s for |
| --- | --- |
| `docker-compose.yml` | Starts MySQL, Postgres, and MongoDB |
| `seed/` | The sample shop data (customers, orders, line items) |
| `seed.sh` | Reloads that sample into a source database |
| `reset-target.sh` | Empties a destination database so you can migrate again |
| `runs/` | One folder per migration direction, each with a `.env` already filled in |
| `bin/` | Piper binary for your OS/platform |

Every engine has a source database named `shop` (already filled) and a destination named `shop_dst` (starts empty). Piper copies *from* `shop` *into* `shop_dst`.

## 1. Start the databases

From this directory:

```bash
docker compose up -d
```

Wait until the three services are healthy. The first start loads the shop automatically.

If you mess up a source and want a clean shop again:

```bash
./seed.sh mysql      # or postgres, mongo, or all
```

## 2. Run your first migration

Pick a direction under `runs/`. The folder name is “source-to-target”. Example: MySQL → Postgres:

```bash
cd runs/mysql-to-postgres
../../bin/piper inspect
../../bin/piper plan
../../bin/piper execute
```

(`piper` works the same if it’s on your `PATH`.)

- **inspect** — looks at the source and target
- **plan** — figures out how to map the shop across engines
- **execute** — actually moves the data

That folder’s `.env` already points Piper at the right URLs. You don’t need to export anything.

The sample shop is small on purpose (4 customers, 5 orders, 8 line items), but it includes foreign keys, JSON, an enum, and a generated column so Piper has real shape to work with.

## 3. Try another direction

Each engine has **one** shared `shop_dst`. If you already migrated into it, clear it before the next run that writes to the same engine:

```bash
cd ../..   # back to the playground root
./reset-target.sh postgres
./reset-target.sh mysql
./reset-target.sh mongo
```

Then `cd` into another folder under `runs/` and run inspect → plan → execute again.

If Postgres says it can’t drop the database, something is still connected (often a leftover Piper session). Stop that, then reset again.

## All six directions

| Folder | Copies from | Into |
| --- | --- | --- |
| `runs/mysql-to-postgres` | MySQL `shop` | Postgres `shop_dst` |
| `runs/postgres-to-mysql` | Postgres `shop` | MySQL `shop_dst` |
| `runs/postgres-to-mongo` | Postgres `shop` | MongoDB `shop_dst` |
| `runs/mongo-to-postgres` | MongoDB `shop` | Postgres `shop_dst` |
| `runs/mysql-to-mongo` | MySQL `shop` | MongoDB `shop_dst` |
| `runs/mongo-to-mysql` | MongoDB `shop` | MySQL `shop_dst` |

## Connection URLs (for poking around)

| Engine | URL |
| --- | --- |
| MySQL source | `mysql://playground:playground@127.0.0.1:3306/shop?sslmode=disable` |
| MySQL target | `mysql://playground:playground@127.0.0.1:3306/shop_dst?sslmode=disable` |
| Postgres source | `postgres://postgres:playground@127.0.0.1:5432/shop?sslmode=disable` |
| Postgres target | `postgres://postgres:playground@127.0.0.1:5432/shop_dst?sslmode=disable` |
| MongoDB source | `mongodb://playground:playground@127.0.0.1:27017/shop?authSource=admin&sslmode=disable` |
| MongoDB target | `mongodb://playground:playground@127.0.0.1:27017/shop_dst?authSource=admin&sslmode=disable` |
