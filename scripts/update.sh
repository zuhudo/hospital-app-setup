#!/usr/bin/env bash
#
# Update all repos to latest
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

echo -e "${BOLD}🔄 Updating Hospital App Repositories${NC}"
echo ""

# Update umbrella repo
log_info "Updating umbrella repo..."
cd "$PROJECT_DIR"
git pull origin main 2>/dev/null || log_info "Umbrella repo: no remote or already up to date"
log_success "Umbrella repo updated"

# Update each component
for dir in app backend web/public web/dashboard; do
    if [[ -d "$PROJECT_DIR/$dir/.git" ]]; then
        log_info "Updating $dir..."
        cd "$PROJECT_DIR/$dir"
        git pull origin main 2>/dev/null || log_info "$dir: no remote or already up to date"
        log_success "$dir updated"
    fi
done

# Reinstall dependencies
echo ""
log_info "Reinstalling dependencies..."

if [[ -d "$PROJECT_DIR/backend" ]]; then
    cd "$PROJECT_DIR/backend"
    go mod tidy 2>/dev/null || true
fi

if [[ -d "$PROJECT_DIR/web/public" ]]; then
    cd "$PROJECT_DIR/web/public"
    pnpm install 2>/dev/null || true
fi

if [[ -d "$PROJECT_DIR/web/dashboard" ]]; then
    cd "$PROJECT_DIR/web/dashboard"
    pnpm install 2>/dev/null || true
fi

echo ""
echo -e "${GREEN}${BOLD}All repos updated!${NC}"
