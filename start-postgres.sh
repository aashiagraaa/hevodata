#!/bin/bash

# PostgreSQL Startup Script for Hevo Data Pipeline Exercise
# This script starts the PostgreSQL Docker container, performs health checks,
# and verifies that tables exist and contain data.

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
DB_PASSWORD="hevo_password"
MAX_WAIT_TIME=60  # Maximum time to wait for database (seconds)

echo "=========================================="
echo "PostgreSQL Startup Script"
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

# Function to check if Docker is running
check_docker() {
    echo "Checking Docker..."
    if ! docker info > /dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker and try again."
        exit 1
    fi
    print_success "Docker is running"
}

# Function to start Docker Compose
start_container() {
    echo ""
    echo "Starting PostgreSQL container..."
    
    # Check if container is already running
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        print_warning "Container ${CONTAINER_NAME} is already running"
        return 0
    fi
    
    # Check if container exists but is stopped
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        print_warning "Container ${CONTAINER_NAME} exists but is stopped. Starting it..."
        docker start ${CONTAINER_NAME}
    else
        # Start with docker-compose
        docker-compose up -d
    fi
    
    print_success "Container started"
}

# Function to wait for database to be ready
wait_for_database() {
    echo ""
    echo "Waiting for database to be ready..."
    
    local elapsed=0
    local interval=2
    
    while [ $elapsed -lt $MAX_WAIT_TIME ]; do
        if docker exec ${CONTAINER_NAME} pg_isready -U ${DB_USER} -d ${DB_NAME} > /dev/null 2>&1; then
            print_success "Database is ready (took ${elapsed}s)"
            return 0
        fi
        
        echo -n "."
        sleep $interval
        elapsed=$((elapsed + interval))
    done
    
    print_error "Database failed to become ready within ${MAX_WAIT_TIME} seconds"
    return 1
}

# Function to verify tables exist
verify_tables() {
    echo ""
    echo "Verifying tables exist..."
    
    local tables=("raw_customers" "raw_orders" "raw_payments")
    
    for table in "${tables[@]}"; do
        local exists=$(docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -tAc \
            "SELECT EXISTS (SELECT FROM information_schema.tables WHERE table_schema = 'public' AND table_name = '${table}');")
        
        if [ "$exists" = "t" ]; then
            print_success "Table ${table} exists"
        else
            print_error "Table ${table} does not exist"
            return 1
        fi
    done
}

# Function to verify tables contain data
verify_data() {
    echo ""
    echo "Verifying tables contain data..."
    
    # Check raw_customers
    local customer_count=$(docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -tAc \
        "SELECT COUNT(*) FROM raw_customers;")
    echo "  raw_customers: ${customer_count} rows"
    
    if [ "$customer_count" -eq 0 ]; then
        print_warning "raw_customers table is empty"
    else
        print_success "raw_customers has data"
    fi
    
    # Check raw_orders
    local order_count=$(docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -tAc \
        "SELECT COUNT(*) FROM raw_orders;")
    echo "  raw_orders: ${order_count} rows"
    
    if [ "$order_count" -eq 0 ]; then
        print_warning "raw_orders table is empty"
    else
        print_success "raw_orders has data"
    fi
    
    # Check raw_payments
    local payment_count=$(docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -tAc \
        "SELECT COUNT(*) FROM raw_payments;")
    echo "  raw_payments: ${payment_count} rows"
    
    if [ "$payment_count" -eq 0 ]; then
        print_warning "raw_payments table is empty"
    else
        print_success "raw_payments has data"
    fi
    
    # Overall check
    if [ "$customer_count" -gt 0 ] && [ "$order_count" -gt 0 ] && [ "$payment_count" -gt 0 ]; then
        print_success "All tables contain data"
        return 0
    else
        print_warning "Some tables are empty. Data may not have loaded correctly."
        return 1
    fi
}

# Function to verify logical replication is enabled
verify_replication() {
    echo ""
    echo "Verifying logical replication configuration..."
    
    local wal_level=$(docker exec ${CONTAINER_NAME} psql -U ${DB_USER} -d ${DB_NAME} -tAc \
        "SHOW wal_level;")
    
    if [ "$wal_level" = "logical" ]; then
        print_success "Logical replication is enabled (wal_level=${wal_level})"
    else
        print_error "Logical replication is NOT enabled (wal_level=${wal_level})"
        return 1
    fi
}

# Function to display connection information
display_connection_info() {
    echo ""
    echo "=========================================="
    echo "PostgreSQL Connection Information"
    echo "=========================================="
    echo "Host:     localhost"
    echo "Port:     5432"
    echo "Database: ${DB_NAME}"
    echo "User:     ${DB_USER}"
    echo "Password: ${DB_PASSWORD}"
    echo ""
    echo "Connection string:"
    echo "postgresql://${DB_USER}:${DB_PASSWORD}@localhost:5432/${DB_NAME}"
    echo "=========================================="
}

# Main execution
main() {
    check_docker
    start_container
    
    if ! wait_for_database; then
        print_error "Failed to start database"
        exit 1
    fi
    
    if ! verify_tables; then
        print_error "Table verification failed"
        exit 1
    fi
    
    if ! verify_data; then
        print_warning "Data verification completed with warnings"
    fi
    
    if ! verify_replication; then
        print_error "Replication verification failed"
        exit 1
    fi
    
    display_connection_info
    
    echo ""
    print_success "PostgreSQL is ready for Hevo pipeline connection!"
    echo ""
}

# Run main function
main
