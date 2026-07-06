#!/usr/bin/env bash
#
# Stop all development servers
#

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'
BOLD='\033[1m'

echo -e "${BOLD}🏥 Stopping Hospital App Servers${NC}"
echo ""

# Kill processes on known ports
for port in 3000 4321 5173; do
    pid=$(lsof -ti :"$port" 2>/dev/null || true)
    if [[ -n "$pid" ]]; then
        kill "$pid" 2>/dev/null || true
        echo -e "${GREEN}[✓]${NC} Stopped process on port $port (PID: $pid)"
    else
        echo -e "${GREEN}[✓]${NC} No process on port $port"
    fi
done

# Stop Docker if running
if command -v docker-compose &>/dev/null; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
    if [[ -f "$PROJECT_DIR/docker-compose.yml" ]]; then
        cd "$PROJECT_DIR"
        docker-compose down 2>/dev/null || true
        echo -e "${GREEN}[✓]${NC} Docker services stopped"
    fi
fi

echo ""
echo -e "${GREEN}${BOLD}All servers stopped!${NC}"
