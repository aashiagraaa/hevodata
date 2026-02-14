# Hevo Data Pipeline Exercise

A complete data engineering pipeline demonstrating the Extract-Load-Transform (ELT) pattern using PostgreSQL, Hevo, Snowflake, and dbt.

## Project Overview

This project implements a modern data pipeline that:
- Extracts data from a PostgreSQL database
- Loads data into Snowflake using Hevo's data integration platform
- Transforms data using dbt to create analytics-ready models

## Architecture

```
PostgreSQL (Docker) → Hevo Pipeline → Snowflake → dbt Transformations → Analytics
```

## Prerequisites

- Docker and Docker Compose
- Snowflake account (free trial available)
- Hevo account
- dbt Core or dbt Cloud
- Git

## Project Structure

```
.
├── data/                      # Sample CSV data files
│   ├── raw_customers.csv
│   ├── raw_orders.csv
│   └── raw_payments.csv
├── docker-compose.yml         # PostgreSQL container configuration
├── init-db.sql               # Database initialization script
├── start-postgres.sh         # Script to start PostgreSQL with health checks
├── stop-postgres.sh          # Script to stop PostgreSQL container
├── verify-postgres.sh        # Script to verify database setup
├── dbt_project/              # dbt transformation project
└── README.md                 # This file
```

## Setup Instructions

### 1. PostgreSQL Setup with Docker

#### Start the PostgreSQL Container

**Option 1: Using the startup script (Recommended)**

The easiest way to start PostgreSQL with automatic health checks and verification:

```bash
./start-postgres.sh
```

This script will:
- Check if Docker is running
- Start the PostgreSQL container
- Wait for the database to be ready
- Verify all tables exist
- Verify tables contain data
- Verify logical replication is enabled
- Display connection information

**Option 2: Using Docker Compose directly**

1. Ensure Docker is running on your system
2. From the project root directory, start the PostgreSQL container:

```bash
docker compose up -d
```

This will:
- Pull the PostgreSQL 14 image if not already available
- Create a container named `hevo-postgres`
- Configure logical replication (required for Hevo CDC)
- Create the database `hevo_source` with user `hevo_user`
- Automatically create tables and load data from CSV files
- Expose PostgreSQL on port 5432

#### Verify the Setup

**Option 1: Using the verification script (Recommended)**

```bash
./verify-postgres.sh
```

This script will check:
- Container status
- Database connectivity
- Table existence
- Data presence
- Logical replication configuration
- Display sample data from each table

**Option 2: Manual verification**

Check that the container is running:

```bash
docker compose ps
```

Check the logs to verify data was loaded successfully:

```bash
docker compose logs postgres
```

You should see messages indicating the number of customers, orders, and payments loaded.

#### Connect to the Database

To connect to the PostgreSQL database:

```bash
docker compose exec postgres psql -U hevo_user -d hevo_source
```

Verify the data:

```sql
SELECT COUNT(*) FROM raw_customers;
SELECT COUNT(*) FROM raw_orders;
SELECT COUNT(*) FROM raw_payments;
```

#### Database Configuration

The PostgreSQL instance is configured with:
- **Database**: `hevo_source`
- **User**: `hevo_user`
- **Password**: `hevo_password`
- **Port**: `5432`
- **Logical Replication**: Enabled (`wal_level=logical`)
- **Max Replication Slots**: 4
- **Max WAL Senders**: 4

These settings are required for Hevo's logical replication (CDC) mode.

#### Stop the Container

**Option 1: Using the stop script**

```bash
./stop-postgres.sh
```

**Option 2: Using Docker Compose directly**

To stop the PostgreSQL container:

```bash
docker compose down
```

To stop and remove all data (including the volume):

```bash
docker compose down -v
```

### Helper Scripts

The project includes three helper scripts for managing PostgreSQL:

1. **start-postgres.sh** - Starts the container with health checks and verification
   - Checks Docker is running
   - Starts the PostgreSQL container
   - Waits for database to be ready
   - Verifies tables and data
   - Displays connection information

2. **stop-postgres.sh** - Stops the PostgreSQL container gracefully

3. **verify-postgres.sh** - Verifies the database setup without starting/stopping
   - Checks container status
   - Verifies database connectivity
   - Checks tables exist and contain data
   - Verifies logical replication is enabled
   - Shows sample data from each table

All scripts are executable and can be run directly from the project root.

### 2. Snowflake Setup

(Instructions to be added)

### 3. Hevo Pipeline Configuration

(Instructions to be added)

### 4. dbt Installation and Setup

(Instructions to be added)

## Running the Pipeline

(Instructions to be added)

## Testing

(Instructions to be added)

## Project Identifiers

- **Hevo Account Team ID**: [To be added]
- **Hevo Pipeline ID**: [To be added]

## Video Walkthrough

[Loom video link to be added]

## Troubleshooting

(Common issues and solutions to be added)

## License

This project is for educational purposes.
