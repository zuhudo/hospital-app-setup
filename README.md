<div align="center">

# 🚀 Hospital App Setup

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Shell](https://img.shields.io/badge/Bash-Script-green)](setup.sh)
[![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Linux-blue)]()

One-command setup for the Hospital & Patient Management System monorepo.

[📱 Mobile](https://github.com/zuhudo/hospital-app-mobile) • [⚙️ Backend](https://github.com/zuhudo/hospital-app-backend) • [🌐 Website](https://github.com/zuhudo/hospital-app-web) • [📊 Dashboard](https://github.com/zuhudo/hospital-app-dashboard) • [📖 Wiki](https://github.com/zuhudo/hospital-app/wiki)

</div>

---

## 🎯 What This Does

This setup script automatically:

1. ✅ Checks all prerequisites (Go, Node.js, pnpm, Flutter)
2. ✅ Clones all component repos into the correct monorepo structure
3. ✅ Installs all dependencies
4. ✅ Creates environment configuration files
5. ✅ Verifies all projects build successfully
6. ✅ Sets up Docker Compose for containerized deployment

## 🚀 Quick Start

```bash
# One-line setup
curl -sSL https://raw.githubusercontent.com/zuhudo/hospital-app-setup/main/setup.sh | bash

# Or clone and run
git clone https://github.com/zuhudo/hospital-app-setup.git
cd hospital-app-setup
chmod +x setup.sh
./setup.sh
```

## 📋 Prerequisites

| Tool | Required | Install |
|------|----------|---------|
| Git | ✅ | [git-scm.com](https://git-scm.com) |
| Go | ✅ | [go.dev](https://go.dev/dl/) |
| Node.js | ✅ | [nodejs.org](https://nodejs.org/) |
| pnpm | ✅ | `npm install -g pnpm` |
| Flutter | Optional | [flutter.dev](https://docs.flutter.dev/get-started/install) |
| Docker | Optional | [docker.com](https://www.docker.com/) |

## 🛠️ Usage

### Full Setup

```bash
./setup.sh
```

### Component-Specific Setup

```bash
./setup.sh --backend      # Backend only
./setup.sh --mobile       # Mobile only
./setup.sh --web          # Website only
./setup.sh --dashboard    # Dashboard only
```

### Skip Dependency Installation

```bash
./setup.sh --skip-deps
```

### Docker Setup

```bash
./setup.sh --docker
```

### Use Existing Files (No Clone)

```bash
./setup.sh --no-clone
```

## 📁 Resulting Structure

After running the setup script:

```
hospital-app-setup/
├── setup.sh              # Main setup script
├── scripts/
│   ├── start.sh          # Start all dev servers
│   ├── stop.sh           # Stop all servers
│   ├── dev.sh            # Quick dev mode
│   ├── update.sh         # Update all repos
│   ├── status.sh         # Show status
│   └── clean.sh          # Clean build artifacts
├── app/                  # Flutter mobile app
├── backend/              # Go + Fiber API
├── web/
│   ├── public/           # Astro website
│   └── dashboard/        # React dashboard
├── docker-compose.yml    # Docker configuration
└── .gitignore            # Git ignore rules
```

## 🎮 Development Commands

### Start All Servers

```bash
./scripts/start.sh
```

Starts:
- Backend API on `http://localhost:3000`
- Public Website on `http://localhost:4321`
- Admin Dashboard on `http://localhost:5173`

### Start Specific Component

```bash
./scripts/dev.sh backend     # Start backend only
./scripts/dev.sh web         # Start website only
./scripts/dev.sh dashboard   # Start dashboard only
./scripts/dev.sh mobile      # Start mobile app
```

### Stop All Servers

```bash
./scripts/stop.sh
```

### Check Status

```bash
./scripts/status.sh
```

### Update All Repos

```bash
./scripts/update.sh
```

### Clean Build Artifacts

```bash
./scripts/clean.sh
```

## 🐳 Docker

```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# View logs
docker-compose logs -f

# Rebuild
docker-compose up -d --build
```

## 🔧 Manual Setup

If you prefer manual setup:

```bash
# 1. Clone repos
git clone https://github.com/zuhudo/hospital-app-mobile.git app
git clone https://github.com/zuhudo/hospital-app-backend.git backend
git clone https://github.com/zuhudo/hospital-app-web.git web/public
git clone https://github.com/zuhudo/hospital-app-dashboard.git web/dashboard

# 2. Setup backend
cd backend
cp .env.example .env
go mod tidy
cd ..

# 3. Setup website
cd web/public
pnpm install
cd ../..

# 4. Setup dashboard
cd web/dashboard
pnpm install
cd ../..

# 5. Setup mobile (requires Flutter)
cd app
flutter create . --org com.zuhudo
flutter pub get
cd ..
```

## 🆘 Troubleshooting

### "Command not found" errors

Install the missing tool:
- **Go**: https://go.dev/dl/
- **Node.js**: https://nodejs.org/
- **pnpm**: `npm install -g pnpm`
- **Flutter**: https://docs.flutter.dev/get-started/install

### Permission denied

```bash
chmod +x setup.sh scripts/*.sh
```

### Port already in use

```bash
./scripts/stop.sh
```

### Dependencies not installing

```bash
./scripts/clean.sh
./setup.sh --no-clone
```

## 📖 Documentation

- [Main Documentation](https://github.com/zuhudo/hospital-app/wiki)
- [Getting Started](https://github.com/zuhudo/hospital-app/wiki/Getting-Started)
- [Architecture](https://github.com/zuhudo/hospital-app/wiki/Architecture)
- [API Documentation](https://github.com/zuhudo/hospital-app/wiki/API-Documentation)

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.
