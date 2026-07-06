#!/usr/bin/env bash
#
# 🏥 Hospital & Patient Management System — Setup Script
#
# This script sets up the complete monorepo with all components:
#   - Mobile App (Flutter)
#   - Backend API (Go + Fiber)
#   - Public Website (Astro)
#   - Admin Dashboard (React + Vite)
#
# Usage:
#   ./setup.sh              # Full setup
#   ./setup.sh --skip-deps  # Skip dependency installation
#   ./setup.sh --backend    # Setup backend only
#   ./setup.sh --mobile     # Setup mobile only
#   ./setup.sh --web        # Setup web only
#   ./setup.sh --dashboard  # Setup dashboard only
#   ./setup.sh --help       # Show help
#

set -euo pipefail

# ============================================
# Colors & Formatting
# ============================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# ============================================
# Constants
# ============================================
ORG="zuhudo"
REPO_BASE="https://github.com/${ORG}"
PROJECT_NAME="hospital-app"
DEFAULT_BRANCH="main"

# Repos
REPO_UMBRELLA="${REPO_BASE}/hospital-app.git"
REPO_MOBILE="${REPO_BASE}/hospital-app-mobile.git"
REPO_BACKEND="${REPO_BASE}/hospital-app-backend.git"
REPO_WEB="${REPO_BASE}/hospital-app-web.git"
REPO_DASHBOARD="${REPO_BASE}/hospital-app-dashboard.git"

# Directories
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="${SCRIPT_DIR}"

# ============================================
# Helper Functions
# ============================================
print_banner() {
    echo ""
    echo -e "${CYAN}${BOLD}"
    echo "  ╔═══════════════════════════════════════════════════════════╗"
    echo "  ║                                                           ║"
    echo "  ║   🏥  Hospital & Patient Management System                ║"
    echo "  ║       Setup Script v1.0.0                                 ║"
    echo "  ║                                                           ║"
    echo "  ╚═══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[!]${NC} $1"
}

log_error() {
    echo -e "${RED}[✗]${NC} $1"
}

log_step() {
    echo ""
    echo -e "${PURPLE}${BOLD}━━━ $1 ━━━${NC}"
}

ask_yes_no() {
    local prompt="$1"
    local default="${2:-y}"
    if [[ "$default" == "y" ]]; then
        read -rp "$(echo -e "${YELLOW}${prompt} [Y/n]: ${NC}")" answer
        answer="${answer:-y}"
    else
        read -rp "$(echo -e "${YELLOW}${prompt} [y/N]: ${NC}")" answer
        answer="${answer:-n}"
    fi
    [[ "$answer" =~ ^[Yy] ]]
}

command_exists() {
    command -v "$1" &>/dev/null
}

# ============================================
# Check Prerequisites
# ============================================
check_prerequisites() {
    log_step "Checking Prerequisites"

    local missing=()

    # Git
    if command_exists git; then
        log_success "Git $(git --version | cut -d' ' -f3)"
    else
        missing+=("git")
        log_error "Git not found"
    fi

    # GitHub CLI
    if command_exists gh; then
        log_success "GitHub CLI $(gh --version | head -1 | cut -d' ' -f3)"
    else
        log_warn "GitHub CLI not found (optional, for wiki/release setup)"
    fi

    # Node.js
    if command_exists node; then
        log_success "Node.js $(node --version)"
    else
        missing+=("node")
        log_error "Node.js not found"
    fi

    # pnpm
    if command_exists pnpm; then
        log_success "pnpm $(pnpm --version)"
    else
        log_warn "pnpm not found — will install"
        if command_exists npm; then
            npm install -g pnpm
            log_success "pnpm installed"
        else
            missing+=("pnpm")
            log_error "Cannot install pnpm (npm not found)"
        fi
    fi

    # Go
    if command_exists go; then
        log_success "Go $(go version | cut -d' ' -f3)"
    else
        missing+=("go")
        log_error "Go not found"
    fi

    # Flutter (optional)
    if command_exists flutter; then
        log_success "Flutter $(flutter --version | head -1 | cut -d' ' -f2)"
    else
        log_warn "Flutter not found (mobile app won't build without it)"
        log_info "Install: https://docs.flutter.dev/get-started/install"
    fi

    # Docker (optional)
    if command_exists docker; then
        log_success "Docker $(docker --version | cut -d' ' -f3 | tr -d ',')"
    else
        log_warn "Docker not found (optional, for containerized deployment)"
    fi

    if [[ ${#missing[@]} -gt 0 ]]; then
        log_error "Missing required tools: ${missing[*]}"
        log_info "Please install them and run this script again."
        exit 1
    fi

    log_success "All required prerequisites met!"
}

# ============================================
# Clone Repositories
# ============================================
clone_repos() {
    log_step "Cloning Repositories"

    cd "$PROJECT_DIR"

    # Clone umbrella repo if not already in it
    if [[ ! -d ".git" ]]; then
        log_info "Cloning umbrella repo..."
        git clone "$REPO_UMBRELLA" temp_umbrella 2>/dev/null || true
        if [[ -d "temp_umbrella" ]]; then
            mv temp_umbrella/.git . 2>/dev/null || true
            mv temp_umbrella/* . 2>/dev/null || true
            mv temp_umbrella/.* . 2>/dev/null || true
            rm -rf temp_umbrella
        fi
    fi

    # Clone mobile app
    if [[ ! -d "app/.git" ]]; then
        log_info "Cloning mobile app..."
        rm -rf app
        git clone "$REPO_MOBILE" app
        log_success "Mobile app cloned"
    else
        log_success "Mobile app already exists"
    fi

    # Clone backend
    if [[ ! -d "backend/.git" ]]; then
        log_info "Cloning backend..."
        rm -rf backend
        git clone "$REPO_BACKEND" backend
        log_success "Backend cloned"
    else
        log_success "Backend already exists"
    fi

    # Clone public website
    if [[ ! -d "web/public/.git" ]]; then
        log_info "Cloning public website..."
        rm -rf web/public
        mkdir -p web
        git clone "$REPO_WEB" web/public
        log_success "Public website cloned"
    else
        log_success "Public website already exists"
    fi

    # Clone admin dashboard
    if [[ ! -d "web/dashboard/.git" ]]; then
        log_info "Cloning admin dashboard..."
        rm -rf web/dashboard
        mkdir -p web
        git clone "$REPO_DASHBOARD" web/dashboard
        log_success "Admin dashboard cloned"
    else
        log_success "Admin dashboard already exists"
    fi

    log_success "All repositories cloned!"
}

# ============================================
# Setup Backend
# ============================================
setup_backend() {
    log_step "Setting Up Backend (Go + Fiber)"

    cd "$PROJECT_DIR/backend"

    # Copy env file
    if [[ ! -f ".env" ]]; then
        cp .env.example .env
        log_success "Created .env from .env.example"
    fi

    # Install dependencies
    log_info "Installing Go dependencies..."
    go mod tidy 2>&1 | tail -1
    log_success "Go dependencies installed"

    # Verify build
    log_info "Verifying build..."
    if go build -o /dev/null ./... 2>&1; then
        log_success "Backend builds successfully"
    else
        log_error "Backend build failed"
        return 1
    fi
}

# ============================================
# Setup Public Website
# ============================================
setup_web() {
    log_step "Setting Up Public Website (Astro)"

    cd "$PROJECT_DIR/web/public"

    # Install dependencies
    log_info "Installing dependencies..."
    pnpm install 2>&1 | tail -3
    log_success "Dependencies installed"

    # Build
    log_info "Building..."
    if pnpm build 2>&1 | tail -3; then
        log_success "Website builds successfully"
    else
        log_error "Website build failed"
        return 1
    fi
}

# ============================================
# Setup Admin Dashboard
# ============================================
setup_dashboard() {
    log_step "Setting Up Admin Dashboard (React + Vite)"

    cd "$PROJECT_DIR/web/dashboard"

    # Install dependencies
    log_info "Installing dependencies..."
    pnpm install 2>&1 | tail -3
    log_success "Dependencies installed"

    # Build
    log_info "Building..."
    if pnpm build 2>&1 | tail -5; then
        log_success "Dashboard builds successfully"
    else
        log_error "Dashboard build failed"
        return 1
    fi
}

# ============================================
# Setup Mobile App
# ============================================
setup_mobile() {
    log_step "Setting Up Mobile App (Flutter)"

    cd "$PROJECT_DIR/app"

    if ! command_exists flutter; then
        log_warn "Flutter not installed — skipping mobile setup"
        log_info "Install Flutter: https://docs.flutter.dev/get-started/install"
        log_info "Then run: cd app && flutter create . && flutter pub get"
        return 0
    fi

    # Create Flutter project if needed
    if [[ ! -f "pubspec.lock" ]]; then
        log_info "Creating Flutter project structure..."
        flutter create . --org com.zuhudo --project-name hospital_app 2>&1 | tail -3
    fi

    # Install dependencies
    log_info "Installing dependencies..."
    flutter pub get 2>&1 | tail -3
    log_success "Dependencies installed"

    # Analyze
    log_info "Analyzing..."
    if flutter analyze --no-fatal-infos 2>&1 | tail -3; then
        log_success "Flutter analysis passed"
    else
        log_warn "Flutter analysis has warnings (non-fatal)"
    fi
}

# ============================================
# Create Docker Compose
# ============================================
create_docker_compose() {
    log_step "Creating Docker Compose Configuration"

    cat > "$PROJECT_DIR/docker-compose.yml" << 'EOF'
version: '3.8'

services:
  # PostgreSQL Database
  postgres:
    image: postgres:16-alpine
    container_name: hospital-db
    environment:
      POSTGRES_USER: hospital
      POSTGRES_PASSWORD: hospital_secret
      POSTGRES_DB: hospital_db
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U hospital -d hospital_db"]
      interval: 10s
      timeout: 5s
      retries: 5

  # Go Backend API
  backend:
    build:
      context: ./backend
      dockerfile: Dockerfile
    container_name: hospital-api
    ports:
      - "3000:3000"
    environment:
      DB_HOST: postgres
      DB_PORT: 5432
      DB_USER: hospital
      DB_PASSWORD: hospital_secret
      DB_NAME: hospital_db
      JWT_SECRET: your-secret-key-change-in-production
    depends_on:
      postgres:
        condition: service_healthy

  # Astro Public Website
  web-public:
    build:
      context: ./web/public
      dockerfile: Dockerfile
    container_name: hospital-web
    ports:
      - "4321:4321"

  # React Admin Dashboard
  dashboard:
    build:
      context: ./web/dashboard
      dockerfile: Dockerfile
    container_name: hospital-dashboard
    ports:
      - "5173:5173"
    environment:
      VITE_API_URL: http://localhost:3000

volumes:
  postgres_data:
EOF

    log_success "docker-compose.yml created"
}

# ============================================
# Create Root .gitignore
# ============================================
create_gitignore() {
    log_step "Creating Root .gitignore"

    cat > "$PROJECT_DIR/.gitignore" << 'EOF'
# ==================== Flutter / Dart ====================
.flutter-plugins
.flutter-plugins-dependencies
.packages
.pub/
.buildlog/
.pubspec.lock
*.iml
.idea/
.DS_Store
app/android/.gradle/
app/android/gradle/
app/android/gradlew
app/android/gradlew.bat
app/android/local.properties
app/ios/Pods/
app/ios/.symlinks/
app/.dart_tool/
app/.packages
app/.pub-cache/
app/.pub/
app/build/

# ==================== Go ====================
backend/vendor/
backend/tmp/
*.exe
*.exe~
*.dll
*.so
*.dylib
*.test
*.out
backend/.env

# ==================== Node / Astro / React ====================
node_modules/
dist/
.output/
.vercel/
.web/
*.tsbuildinfo
web/public/.astro/
web/dashboard/node_modules/
web/dashboard/dist/

# ==================== IDEs ====================
.vscode/
.idea/
*.swp
*.swo
*~
.DS_Store
Thumbs.db

# ==================== Environment ====================
.env
.env.local
.env.*.local
*.log
EOF

    log_success ".gitignore created"
}

# ============================================
# Print Summary
# ============================================
print_summary() {
    log_step "Setup Complete! 🎉"

    echo ""
    echo -e "${GREEN}${BOLD}Your Hospital & Patient Management System is ready!${NC}"
    echo ""
    echo -e "${CYAN}📁 Project Structure:${NC}"
    echo "  hospital-app/"
    echo "  ├── app/           → Flutter mobile app"
    echo "  ├── backend/       → Go + Fiber API"
    echo "  └── web/"
    echo "      ├── public/    → Astro website"
    echo "      └── dashboard/ → React dashboard"
    echo ""
    echo -e "${CYAN}🚀 Start Development:${NC}"
    echo ""
    echo -e "  ${BOLD}Backend:${NC}"
    echo "    cd backend && go run main.go"
    echo ""
    echo -e "  ${BOLD}Public Website:${NC}"
    echo "    cd web/public && pnpm dev"
    echo ""
    echo -e "  ${BOLD}Admin Dashboard:${NC}"
    echo "    cd web/dashboard && pnpm dev"
    echo ""
    echo -e "  ${BOLD}Mobile App:${NC}"
    echo "    cd app && flutter run"
    echo ""
    echo -e "  ${BOLD}Docker (all services):${NC}"
    echo "    docker-compose up -d"
    echo ""
    echo -e "${CYAN}📖 Documentation:${NC}"
    echo "  https://github.com/zuhudo/hospital-app/wiki"
    echo ""
    echo -e "${CYAN}🔗 Repositories:${NC}"
    echo "  • https://github.com/zuhudo/hospital-app"
    echo "  • https://github.com/zuhudo/hospital-app-mobile"
    echo "  • https://github.com/zuhudo/hospital-app-backend"
    echo "  • https://github.com/zuhudo/hospital-app-web"
    echo "  • https://github.com/zuhudo/hospital-app-dashboard"
    echo ""
    echo -e "${GREEN}Happy coding! 🚀${NC}"
}

# ============================================
# Help
# ============================================
show_help() {
    echo "Hospital & Patient Management System — Setup Script"
    echo ""
    echo "Usage:"
    echo "  ./setup.sh [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --help         Show this help message"
    echo "  --skip-deps    Skip dependency installation"
    echo "  --backend      Setup backend only"
    echo "  --mobile       Setup mobile only"
    echo "  --web          Setup web only"
    echo "  --dashboard    Setup dashboard only"
    echo "  --no-clone     Skip repo cloning (use existing files)"
    echo "  --docker       Setup with Docker"
    echo ""
    echo "Examples:"
    echo "  ./setup.sh                    # Full setup"
    echo "  ./setup.sh --backend          # Backend only"
    echo "  ./setup.sh --skip-deps        # Skip dependency installation"
    echo "  ./setup.sh --docker           # Setup with Docker"
}

# ============================================
# Main
# ============================================
main() {
    local skip_deps=false
    local setup_all=true
    local setup_backend_only=false
    local setup_mobile_only=false
    local setup_web_only=false
    local setup_dashboard_only=false
    local no_clone=false
    local use_docker=false

    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --help|-h)
                show_help
                exit 0
                ;;
            --skip-deps)
                skip_deps=true
                shift
                ;;
            --backend)
                setup_all=false
                setup_backend_only=true
                shift
                ;;
            --mobile)
                setup_all=false
                setup_mobile_only=true
                shift
                ;;
            --web)
                setup_all=false
                setup_web_only=true
                shift
                ;;
            --dashboard)
                setup_all=false
                setup_dashboard_only=true
                shift
                ;;
            --no-clone)
                no_clone=true
                shift
                ;;
            --docker)
                use_docker=true
                shift
                ;;
            *)
                log_error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done

    print_banner

    # Check prerequisites
    if [[ "$skip_deps" == false ]]; then
        check_prerequisites
    fi

    # Clone repos
    if [[ "$no_clone" == false ]]; then
        clone_repos
    fi

    # Create root files
    create_gitignore
    create_docker_compose

    # Setup components
    if [[ "$setup_all" == true ]]; then
        setup_backend
        setup_web
        setup_dashboard
        setup_mobile
    else
        if [[ "$setup_backend_only" == true ]]; then setup_backend; fi
        if [[ "$setup_web_only" == true ]]; then setup_web; fi
        if [[ "$setup_dashboard_only" == true ]]; then setup_dashboard; fi
        if [[ "$setup_mobile_only" == true ]]; then setup_mobile; fi
    fi

    # Docker setup
    if [[ "$use_docker" == true ]]; then
        if command_exists docker-compose; then
            log_step "Starting Docker Services"
            docker-compose up -d
            log_success "Docker services started"
        else
            log_warn "docker-compose not found"
        fi
    fi

    print_summary
}

# Run main
main "$@"
