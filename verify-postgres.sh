#!/bin/bash

# PostgreSQL Verification Script for Hevo Data Pipeline Exercise
# This script verifies that the PostgreSQL database is properly configured
# without starting or stopping the container

set -e  # Exit on error

# Color codes for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Configuration
CONTAINER_NAME="hevo-postgres"
DB_NAME="hevo_source"
DB_USER="hevo_user"

echo "=========================================="
echo "PostgreSQL Verification Script"
echo "=========================================="

# Function to print colored messages
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Check if container is running
echo ""
echo "Checking container status..."
if ! docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    print_error "Container ${CONTAINER_NAME} is not running"
    echo ""
    echo "Run './start-postgres.sh' to start the database"
    exit 1
fi
print_success "Container is running"

# Check database connectivity
echo ""
echo "Checking database connectivity..."
if docker exec ${CONTAINER_NAME} pg_isready -U ${DB_USER} -d ${DB_NAME} > /dev/null 2>&1; then
    print_success "Database is accepting connections"
else
    print_error "Database is not ready"
    exit 1
fi

# Verify tables exist
echo ""
echo "Verifying tables..."
tables=("raw_customers" "raw_orders" "raw_payments")
all_tables_exist=true

for table in "${tables[@]}"; do
    exists=$(docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -tAc \
        "SELECT EXISTS (SELECT FROM information_schema.tables WHERE table_schema = 'public' AND table_name = '${table}');")
    
    if [ "$exists" = "t" ]; then
        print_success "Table ${table} exists"
    else
        print_error "Table ${table} does not exist"
        all_tables_exist=false
    fi
done

# Check data in tables
echo ""
echo "Checking table data..."
customer_count=$(docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -tAc \
    "SELECT COUNT(*) FROM raw_customers;")
order_count=$(docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -tAc \
    "SELECT COUNT(*) FROM raw_orders;")
payment_count=$(docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -tAc \
    "SELECT COUNT(*) FROM raw_payments;")

echo "  raw_customers: ${customer_count} rows"
echo "  raw_orders: ${order_count} rows"
echo "  raw_payments: ${payment_count} rows"

if [ "$customer_count" -gt 0 ] && [ "$order_count" -gt 0 ] && [ "$payment_count" -gt 0 ]; then
    print_success "All tables contain data"
else
    print_warning "Some tables are empty"
fi

# Verify logical replication
echo ""
echo "Checking logical replication..."
wal_level=$(docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -tAc \
    "SHOW wal_level;")

if [ "$wal_level" = "logical" ]; then
    print_success "Logical replication is enabled (wal_level=${wal_level})"
else
    print_error "Logical replication is NOT enabled (wal_level=${wal_level})"
fi

# Display sample data
echo ""
echo "=========================================="
echo "Sample Data Preview"
echo "=========================================="
echo ""
echo "Customers (first 3):"
docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -c \
    "SELECT * FROM raw_customers LIMIT 3;" 2>/dev/null || true

echo ""
echo "Orders (first 3):"
docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -c \
    "SELECT * FROM raw_orders LIMIT 3;" 2>/dev/null || true

echo ""
echo "Payments (first 3):"
docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -c \
    "SELECT * FROM raw_payments LIMIT 3;" 2>/dev/null || true

echo ""
echo "=========================================="
print_success "Verification complete!"
echo "=========================================="
