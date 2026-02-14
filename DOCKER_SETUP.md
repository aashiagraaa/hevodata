# Docker PostgreSQL Setup - Quick Reference

## Quick Start

```bash
# Start PostgreSQL
docker compose up -d

# Check status
docker compose ps

# View logs
docker compose logs -f postgres

# Connect to database
docker compose exec postgres psql -U hevo_user -d hevo_source

# Stop PostgreSQL
docker compose down
```

## Database Credentials

- **Host**: localhost
- **Port**: 5432
- **Database**: hevo_source
- **User**: hevo_user
- **Password**: hevo_password

## Tables Created

1. **raw_customers** - Customer master data (12 records)
2. **raw_orders** - Order transactions (16 records)
3. **raw_payments** - Payment transactions (18 records)

## Logical Replication Configuration

The PostgreSQL instance is pre-configured for Hevo's logical replication:

- `wal_level=logical` - Enables logical replication
- `max_replication_slots=4` - Allows up to 4 replication slots
- `max_wal_senders=4` - Allows up to 4 concurrent replication connections

## Data Persistence

Data is persisted in a Docker volume named `postgres_data`. To completely reset:

```bash
docker compose down -v
docker compose up -d
```

## Troubleshooting

### Port 5432 Already in Use

If you have another PostgreSQL instance running:

```bash
# Option 1: Stop the other PostgreSQL
brew services stop postgresql  # macOS
sudo systemctl stop postgresql # Linux

# Option 2: Change the port in docker-compose.yml
ports:
  - "5433:5432"  # Use port 5433 on host
```

### Container Won't Start

Check the logs:

```bash
docker compose logs postgres
```

### Data Not Loading

Verify CSV files exist:

```bash
ls -la data/
```

Check initialization logs:

```bash
docker compose logs postgres | grep -i "loaded"
```

## Connecting from Hevo

When configuring Hevo source:

1. **Host**: Use `host.docker.internal` (macOS/Windows) or your machine's IP address
2. **Port**: 5432
3. **Database**: hevo_source
4. **User**: hevo_user
5. **Password**: hevo_password
6. **Replication Mode**: Logical Replication
7. **Tables**: Select raw_customers, raw_orders, raw_payments
