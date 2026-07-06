#!/usr/bin/env bash
#
# Clean build artifacts and dependencies
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'
BOLD='\033[1m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }

echo -e "${BOLD}🧹 Cleaning Hospital App${NC}"
echo ""

# Clean backend
if [[ -d "$PROJECT_DIR/backend" ]]; then
    log_info "Cleaning backend..."
    cd "$PROJECT_DIR/backend"
    rm -f server
    go clean -cache 2>/dev/null || true
    log_success "Backend cleaned"
fi

# Clean public website
if [[ -d "$PROJECT_DIR/web/public" ]]; then
    log_info "Cleaning public website..."
    cd "$PROJECT_DIR/web/public"
    rm -rf dist .astro node_modules
    log_success "Public website cleaned"
fi

# Clean dashboard
if [[ -d "$PROJECT_DIR/web/dashboard" ]]; then
    log_info "Cleaning dashboard..."
    cd "$PROJECT_DIR/web/dashboard"
    rm -rf dist node_modules
    log_success "Dashboard cleaned"
fi

# Clean mobile
if [[ -d "$PROJECT_DIR/app" ]]; then
    log_info "Cleaning mobile app..."
    cd "$PROJECT_DIR/app"
    rm -rf build .dart_tool .packages
    log_success "Mobile app cleaned"
fi

echo ""
echo -e "${GREEN}${BOLD}All build artifacts cleaned!${NC}"
echo -e "${YELLOW}Run './setup.sh --no-clone' to reinstall dependencies${NC}"
