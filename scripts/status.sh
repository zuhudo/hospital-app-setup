#!/usr/bin/env bash
#
# Show status of all components
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
BOLD='\033[1m'

echo -e "${BOLD}🏥 Hospital App Status${NC}"
echo ""

# Check ports
echo -e "${BLUE}Services:${NC}"
for port_info in "3000:Backend API" "4321:Public Website" "5173:Dashboard"; do
    port="${port_info%%:*}"
    name="${port_info##*:}"
    pid=$(lsof -ti :"$port" 2>/dev/null || true)
    if [[ -n "$pid" ]]; then
        echo -e "  ${GREEN}●${NC} $name — Running on port $port (PID: $pid)"
    else
        echo -e "  ${RED}○${NC} $name — Not running"
    fi
done

echo ""
echo -e "${BLUE}Repositories:${NC}"
for dir in app backend web/public web/dashboard; do
    if [[ -d "$PROJECT_DIR/$dir/.git" ]]; then
        cd "$PROJECT_DIR/$dir"
        branch=$(git branch --show-current 2>/dev/null || echo "unknown")
        commit=$(git log -1 --format="%h" 2>/dev/null || echo "unknown")
        echo -e "  ${GREEN}●${NC} $dir — branch: $branch, commit: $commit"
    else
        echo -e "  ${RED}○${NC} $dir — Not cloned"
    fi
done

echo ""
echo -e "${BLUE}Docker:${NC}"
if command -v docker &>/dev/null; then
    containers=$(docker ps --filter "name=hospital" --format "{{.Names}}: {{.Status}}" 2>/dev/null || true)
    if [[ -n "$containers" ]]; then
        echo "$containers" | while read -r line; do
            echo -e "  ${GREEN}●${NC} $line"
        done
    else
        echo -e "  ${YELLOW}○${NC} No hospital containers running"
    fi
else
    echo -e "  ${YELLOW}○${NC} Docker not installed"
fi
