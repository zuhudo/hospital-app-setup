#!/usr/bin/env bash
#
# Start all development servers
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
BOLD='\033[1m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[!]${NC} $1"; }

echo -e "${BOLD}🏥 Starting Hospital App Development Servers${NC}"
echo ""

# Track PIDs
PIDS=()

# Cleanup on exit
cleanup() {
    echo ""
    log_info "Stopping all servers..."
    for pid in "${PIDS[@]}"; do
        kill "$pid" 2>/dev/null || true
    done
    log_success "All servers stopped"
    exit 0
}
trap cleanup SIGINT SIGTERM

# Start Backend
if [[ -d "$PROJECT_DIR/backend" ]]; then
    log_info "Starting Backend API on port 3000..."
    cd "$PROJECT_DIR/backend"
    go run main.go &
    PIDS+=($!)
    log_success "Backend started (PID: ${PIDS[-1]})"
fi

# Start Public Website
if [[ -d "$PROJECT_DIR/web/public" ]]; then
    log_info "Starting Public Website on port 4321..."
    cd "$PROJECT_DIR/web/public"
    pnpm dev &
    PIDS+=($!)
    log_success "Website started (PID: ${PIDS[-1]})"
fi

# Start Dashboard
if [[ -d "$PROJECT_DIR/web/dashboard" ]]; then
    log_info "Starting Dashboard on port 5173..."
    cd "$PROJECT_DIR/web/dashboard"
    pnpm dev &
    PIDS+=($!)
    log_success "Dashboard started (PID: ${PIDS[-1]})"
fi

echo ""
echo -e "${GREEN}${BOLD}All servers started!${NC}"
echo ""
echo -e "  🌐 Backend API:    http://localhost:3000"
echo -e "  🌐 Public Website: http://localhost:4321"
echo -e "  🌐 Dashboard:      http://localhost:5173"
echo ""
echo -e "${YELLOW}Press Ctrl+C to stop all servers${NC}"
echo ""

# Wait for all background processes
wait
