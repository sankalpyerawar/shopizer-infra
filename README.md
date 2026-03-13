# Shopizer Infrastructure

Infrastructure as Code for Shopizer e-commerce application using Terraform.

## Repository Structure

```
.
├── docker/                 # Docker deployment (Docker Compose via Terraform)
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── k8s/                    # Kubernetes deployment (Colima/k3s)
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── README.md
│   └── modules/
│       ├── database/       # MySQL module
│       ├── backend/        # Backend API module
│       └── frontend/       # Frontend module (reusable)
└── docs/
    ├── DEPLOYMENT.md       # Deployment guide
    └── K8S_ARCHITECTURE.md # Kubernetes architecture diagram
```

## Deployments

### Docker Deployment
Simple Docker Compose deployment for local development.

**Services:**
- MySQL 8.0 (port 3306)
- Backend API (port 8080)
- Shop Frontend (port 3000)
- Admin Frontend (port 4200)

**Deploy:**
```bash
cd docker
terraform init
terraform apply -var="repo=<your-github-username>/shopizer"
```

### Kubernetes Deployment
Production-ready Kubernetes deployment for Colima/k3s.

**Services:**
- MySQL (ClusterIP)
- Backend API (NodePort 30080)
- Shop Frontend (NodePort 30000)
- Admin Frontend (NodePort 30200)

**Deploy:**
```bash
# Start Colima with Kubernetes
colima start --kubernetes --cpu 4 --memory 8

# Deploy infrastructure
cd k8s
terraform init
terraform apply

# Access services
open http://localhost:30000  # Shop
open http://localhost:30200  # Admin
open http://localhost:30080  # Backend API
```

## Prerequisites

- Terraform >= 1.0
- Docker Desktop or Colima
- kubectl (for Kubernetes deployment)
- k9s (optional, for Kubernetes monitoring)

## Container Images

All images are hosted on GitHub Container Registry (GHCR):
- `ghcr.io/<username>/shopizer/shopizer-backend:latest`
- `ghcr.io/<username>/shopizer-shop-reactjs:latest`
- `ghcr.io/<username>/shopizer-admin:latest`

## Configuration

### Docker
Variables in `docker/variables.tf`:
- `repo`: GitHub repository path
- `mysql_root_password`: MySQL root password (sensitive)
- `mysql_password`: Application database password (sensitive)
- `backend_memory`: Backend JVM memory limit

### Kubernetes
Variables in `k8s/variables.tf`:
- `namespace`: Kubernetes namespace (default: shopizer)
- `backend_image`: Backend container image
- `shop_image`: Shop frontend image
- `admin_image`: Admin frontend image
- `mysql_root_password`: MySQL root password (sensitive)
- `mysql_password`: Application database password (sensitive)

## Documentation

- [Deployment Guide](docs/DEPLOYMENT.md) - Detailed deployment instructions
- [K8s Architecture](docs/K8S_ARCHITECTURE.md) - Kubernetes architecture diagram

## CI/CD

This infrastructure is designed to work with GitHub Actions CI/CD pipelines that build and push images to GHCR.

## License

MIT
