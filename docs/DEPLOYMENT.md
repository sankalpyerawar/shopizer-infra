# Deployment Guide

This project supports two deployment methods:

## 1. Local Build Deployment (Original)

Builds Docker images locally from source code.

```bash
# Deploy shop services
docker compose up -d

# Deploy with admin panel
docker compose --profile admin up -d
```

## 2. GHCR Deployment (CI/CD)

Pulls pre-built images from GitHub Container Registry.

### Prerequisites

Authenticate with GHCR (one-time setup):

```bash
# Create a GitHub Personal Access Token with 'read:packages' scope
# Then login:
docker login ghcr.io -u YOUR_GITHUB_USERNAME
```

### Deploy

```bash
# Deploy shop services
./deploy-ghcr.sh

# Deploy with admin panel
./deploy-ghcr.sh --with-admin
```

Or manually:

```bash
# Set your GitHub repository (if different)
export GITHUB_REPO="your-username/your-repo"

# Pull images
docker pull ghcr.io/$GITHUB_REPO/shopizer-backend:latest
docker pull ghcr.io/$GITHUB_REPO/shopizer-shop-reactjs:latest
docker pull ghcr.io/$GITHUB_REPO/shopizer-admin:latest

# Deploy
docker compose -f docker-compose.ghcr.yml up -d

# Or with admin
docker compose -f docker-compose.ghcr.yml --profile admin up -d
```

## Services

- **Backend**: http://localhost:8080
- **Shop Frontend**: http://localhost:3000
- **Admin Panel**: http://localhost:4200 (when deployed with `--profile admin`)

## Managing Deployments

```bash
# View logs
docker compose logs -f

# Stop services
docker compose down

# Stop and remove volumes
docker compose down -v
```
