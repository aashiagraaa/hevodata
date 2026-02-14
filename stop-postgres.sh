#!/bin/bash

# PostgreSQL Stop Script for Hevo Data Pipeline Exercise
# This script stops the PostgreSQL Docker container

set -e  # Exit on error

# Color codes for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Configuration
CONTAINER_NAME="hevo-postgres"

echo "=========================================="
echo "PostgreSQL Stop Script"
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
if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo "Stopping PostgreSQL container..."
    docker-compose down
    print_success "PostgreSQL container stopped"
else
    print_warning "Container ${CONTAINER_NAME} is not running"
fi

echo ""
echo "To remove all data and start fresh, run:"
echo "  docker-compose down -v"
echo ""
