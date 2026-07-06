#!/usr/bin/env bash
#
# Quick dev mode — start a specific component
#
# Usage:
#   ./scripts/dev.sh backend
#   ./scripts/dev.sh web
#   ./scripts/dev.sh dashboard
#   ./scripts/dev.sh mobile
#   ./scripts/dev.sh all
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'
BOLD='\033[1m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }

component="${1:-all}"

start_backend() {
    log_info "Starting Backend API..."
    cd "$PROJECT_DIR/backend"
    go run main.go
}

start_web() {
    log_info "Starting Public Website..."
    cd "$PROJECT_DIR/web/public"
    pnpm dev
}

start_dashboard() {
    log_info "Starting Dashboard..."
    cd "$PROJECT_DIR/web/dashboard"
    pnpm dev
}

start_mobile() {
    log_info "Starting Mobile App..."
    cd "$PROJECT_DIR/app"
    flutter run
}

start_all() {
    echo -e "${BOLD}🏥 Starting All Services${NC}"
    echo ""
    "$SCRIPT_DIR/start.sh"
}

case "$component" in
    backend)
        start_backend
        ;;
    web|website)
        start_web
        ;;
    dashboard|dash)
        start_dashboard
        ;;
    mobile|app)
        start_mobile
        ;;
    all)
        start_all
        ;;
    *)
        echo "Usage: $0 [backend|web|dashboard|mobile|all]"
        exit 1
        ;;
esac
