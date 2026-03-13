# Shopizer Kubernetes Deployment Architecture

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          macOS Host (Colima VM)                              │
│                                                                               │
│  ┌────────────────────────────────────────────────────────────────────────┐ │
│  │                    Kubernetes Cluster (k3s)                             │ │
│  │                                                                          │ │
│  │  ┌──────────────────────────────────────────────────────────────────┐  │ │
│  │  │                    Namespace: shopizer                            │  │ │
│  │  │                                                                    │  │ │
│  │  │  ┌─────────────────────────────────────────────────────────────┐ │  │ │
│  │  │  │                    Database Layer                            │ │  │ │
│  │  │  │                                                               │ │  │ │
│  │  │  │  ┌──────────────────────────────────────────────────────┐   │ │  │ │
│  │  │  │  │  MySQL Deployment                                     │   │ │  │ │
│  │  │  │  │  ┌────────────────────────────────────────────────┐  │   │ │  │ │
│  │  │  │  │  │  Pod: mysql-xxxxxxxxx-xxxxx                    │  │   │ │  │ │
│  │  │  │  │  │  Image: mysql:8.0                              │  │   │ │  │ │
│  │  │  │  │  │  Port: 3306                                    │  │   │ │  │ │
│  │  │  │  │  │  Volume: PVC (5Gi)                             │  │   │ │  │ │
│  │  │  │  │  │  Secrets: mysql-secret                         │  │   │ │  │ │
│  │  │  │  │  └────────────────────────────────────────────────┘  │   │ │  │ │
│  │  │  │  └──────────────────────────────────────────────────────┘   │ │  │ │
│  │  │  │                           │                                  │ │  │ │
│  │  │  │                           ▼                                  │ │  │ │
│  │  │  │  ┌──────────────────────────────────────────────────────┐   │ │  │ │
│  │  │  │  │  Service: shopizer-mysql                             │   │ │  │ │
│  │  │  │  │  Type: ClusterIP                                     │   │ │  │ │
│  │  │  │  │  Port: 3306                                          │   │ │  │ │
│  │  │  │  └──────────────────────────────────────────────────────┘   │ │  │ │
│  │  │  └─────────────────────────────────────────────────────────────┘ │  │ │
│  │  │                                                                    │  │ │
│  │  │  ┌─────────────────────────────────────────────────────────────┐ │  │ │
│  │  │  │                    Backend Layer                             │ │  │ │
│  │  │  │                                                               │ │  │ │
│  │  │  │  ┌──────────────────────────────────────────────────────┐   │ │  │ │
│  │  │  │  │  Backend Deployment                                   │   │ │  │ │
│  │  │  │  │  ┌────────────────────────────────────────────────┐  │   │ │  │ │
│  │  │  │  │  │  Pod: shopizer-backend-xxxxxxxxx-xxxxx         │  │   │ │  │ │
│  │  │  │  │  │  Image: ghcr.io/.../shopizer-backend:latest    │  │   │ │  │ │
│  │  │  │  │  │  Port: 8080                                    │  │   │ │  │ │
│  │  │  │  │  │  Env: SPRING_DATASOURCE_URL                    │  │   │ │  │ │
│  │  │  │  │  │       -> jdbc:mysql://shopizer-mysql:3306      │  │   │ │  │ │
│  │  │  │  │  │  Probes:                                       │  │   │ │  │ │
│  │  │  │  │  │    - Readiness: 180s delay                     │  │   │ │  │ │
│  │  │  │  │  │    - Liveness: 300s delay                      │  │   │ │  │ │
│  │  │  │  │  └────────────────────────────────────────────────┘  │   │ │  │ │
│  │  │  │  └──────────────────────────────────────────────────────┘   │ │  │ │
│  │  │  │                           │                                  │ │  │ │
│  │  │  │                           ▼                                  │ │  │ │
│  │  │  │  ┌──────────────────────────────────────────────────────┐   │ │  │ │
│  │  │  │  │  Service: shopizer-backend                           │   │ │  │ │
│  │  │  │  │  Type: NodePort                                      │   │ │  │ │
│  │  │  │  │  Port: 8080 -> NodePort: 30080                       │   │ │  │ │
│  │  │  │  └──────────────────────────────────────────────────────┘   │ │  │ │
│  │  │  └─────────────────────────────────────────────────────────────┘ │  │ │
│  │  │                                                                    │  │ │
│  │  │  ┌─────────────────────────────────────────────────────────────┐ │  │ │
│  │  │  │                    Frontend Layer                            │ │  │ │
│  │  │  │                                                               │ │  │ │
│  │  │  │  ┌──────────────────────────────────────────────────────┐   │ │  │ │
│  │  │  │  │  Shop Frontend Deployment                            │   │ │  │ │
│  │  │  │  │  ┌────────────────────────────────────────────────┐  │   │ │  │ │
│  │  │  │  │  │  Pod: shopizer-shop-xxxxxxxxx-xxxxx            │  │   │ │  │ │
│  │  │  │  │  │  Image: ghcr.io/.../shopizer-shop:latest       │  │   │ │  │ │
│  │  │  │  │  │  Port: 80 (nginx)                              │  │   │ │  │ │
│  │  │  │  │  │  Env: APP_BASE_URL=http://localhost:30080      │  │   │ │  │ │
│  │  │  │  │  └────────────────────────────────────────────────┘  │   │ │  │ │
│  │  │  │  └──────────────────────────────────────────────────────┘   │ │  │ │
│  │  │  │                           │                                  │ │  │ │
│  │  │  │                           ▼                                  │ │  │ │
│  │  │  │  ┌──────────────────────────────────────────────────────┐   │ │  │ │
│  │  │  │  │  Service: shopizer-shop                              │   │ │  │ │
│  │  │  │  │  Type: NodePort                                      │   │ │  │ │
│  │  │  │  │  Port: 80 -> NodePort: 30000                         │   │ │  │ │
│  │  │  │  └──────────────────────────────────────────────────────┘   │ │  │ │
│  │  │  │                                                               │ │  │ │
│  │  │  │  ┌──────────────────────────────────────────────────────┐   │ │  │ │
│  │  │  │  │  Admin Frontend Deployment                           │   │ │  │ │
│  │  │  │  │  ┌────────────────────────────────────────────────┐  │   │ │  │ │
│  │  │  │  │  │  Pod: shopizer-admin-xxxxxxxxx-xxxxx           │  │   │ │  │ │
│  │  │  │  │  │  Image: ghcr.io/.../shopizer-admin:latest      │  │   │ │  │ │
│  │  │  │  │  │  Port: 80 (nginx)                              │  │   │ │  │ │
│  │  │  │  │  │  Env: APP_BASE_URL=http://localhost:30080/api  │  │   │ │  │ │
│  │  │  │  │  └────────────────────────────────────────────────┘  │   │ │  │ │
│  │  │  │  └──────────────────────────────────────────────────────┘   │ │  │ │
│  │  │  │                           │                                  │ │  │ │
│  │  │  │                           ▼                                  │ │  │ │
│  │  │  │  ┌──────────────────────────────────────────────────────┐   │ │  │ │
│  │  │  │  │  Service: shopizer-admin                             │   │ │  │ │
│  │  │  │  │  Type: NodePort                                      │   │ │  │ │
│  │  │  │  │  Port: 80 -> NodePort: 30200                         │   │ │  │ │
│  │  │  │  └──────────────────────────────────────────────────────┘   │ │  │ │
│  │  │  └─────────────────────────────────────────────────────────────┘ │  │ │
│  │  └──────────────────────────────────────────────────────────────────┘  │ │
│  └────────────────────────────────────────────────────────────────────────┘ │
│                                                                               │
│  Access Points (NodePorts):                                                  │
│  ┌─────────────────────────────────────────────────────────────────────┐    │
│  │  localhost:30080  →  Backend API                                     │    │
│  │  localhost:30000  →  Shop Frontend                                   │    │
│  │  localhost:30200  →  Admin Frontend                                  │    │
│  └─────────────────────────────────────────────────────────────────────┘    │
└───────────────────────────────────────────────────────────────────────────────┘
```

## Component Details

### Infrastructure
- **Platform**: Colima (macOS Virtualization.Framework)
- **Kubernetes**: k3s (lightweight Kubernetes)
- **Storage**: local-path provisioner (WaitForFirstConsumer)
- **Namespace**: shopizer

### Database Layer
- **Deployment**: mysql
- **Image**: mysql:8.0
- **Replicas**: 1
- **Storage**: 5Gi PersistentVolumeClaim
- **Service**: shopizer-mysql (ClusterIP)
- **Port**: 3306
- **Secrets**: mysql-secret (root-password, password)
- **Environment**:
  - MYSQL_ROOT_PASSWORD: (from secret)
  - MYSQL_DATABASE: SALESMANAGER
  - MYSQL_USER: shopizer
  - MYSQL_PASSWORD: (from secret)

### Backend Layer
- **Deployment**: shopizer-backend
- **Image**: ghcr.io/sankalpyerawar/shopizer/shopizer-backend:latest
- **Replicas**: 1
- **Service**: shopizer-backend (NodePort 30080)
- **Container Port**: 8080
- **Health Checks**:
  - Readiness Probe: /actuator/health (180s initial delay)
  - Liveness Probe: /actuator/health (300s initial delay)
- **Environment**:
  - JAVA_OPTS: -Xmx512m
  - SPRING_DATASOURCE_URL: jdbc:mysql://shopizer-mysql:3306/SALESMANAGER
  - SPRING_DATASOURCE_USERNAME: shopizer
  - SPRING_DATASOURCE_PASSWORD: shopizer123
  - SPRING_JPA_HIBERNATE_DDL_AUTO: update

### Frontend Layer

#### Shop Frontend
- **Deployment**: shopizer-shop
- **Image**: ghcr.io/sankalpyerawar/shopizer-shop-reactjs:latest
- **Replicas**: 1
- **Service**: shopizer-shop (NodePort 30000)
- **Container Port**: 80
- **Environment**:
  - APP_BASE_URL: http://localhost:30080
  - APP_MERCHANT: DEFAULT

#### Admin Frontend
- **Deployment**: shopizer-admin
- **Image**: ghcr.io/sankalpyerawar/shopizer-admin:latest
- **Replicas**: 1
- **Service**: shopizer-admin (NodePort 30200)
- **Container Port**: 80
- **Environment**:
  - APP_BASE_URL: http://localhost:30080/api

## Network Flow

```
User Browser
    │
    ├─→ http://localhost:30000 (Shop)
    │       │
    │       └─→ NodePort 30000 → shopizer-shop:80
    │               │
    │               └─→ API calls → http://localhost:30080
    │
    ├─→ http://localhost:30200 (Admin)
    │       │
    │       └─→ NodePort 30200 → shopizer-admin:80
    │               │
    │               └─→ API calls → http://localhost:30080/api
    │
    └─→ http://localhost:30080 (Backend API)
            │
            └─→ NodePort 30080 → shopizer-backend:8080
                    │
                    └─→ Database → shopizer-mysql:3306
```

## Terraform Module Structure

```
infra/k8s/
├── main.tf                    # Root module with namespace and module calls
├── variables.tf               # Root variables
├── outputs.tf                 # Access URLs
├── README.md                  # Deployment instructions
└── modules/
    ├── database/              # MySQL StatefulSet module
    │   ├── main.tf           # Deployment, PVC, Secret, Service
    │   ├── variables.tf
    │   └── outputs.tf
    ├── backend/               # Backend Deployment module
    │   ├── main.tf           # Deployment, Service (NodePort)
    │   ├── variables.tf
    │   └── outputs.tf
    └── frontend/              # Reusable frontend module
        ├── main.tf           # Deployment, Service (NodePort)
        ├── variables.tf
        └── outputs.tf
```

## Key Features

1. **Modular Design**: Each component (database, backend, frontends) can be deployed/updated independently
2. **Health Checks**: Readiness and liveness probes ensure pods are healthy before receiving traffic
3. **Persistent Storage**: MySQL data persists across pod restarts
4. **Secrets Management**: Sensitive data stored in Kubernetes secrets
5. **NodePort Access**: Direct access from host machine without ingress controller
6. **Rolling Updates**: Zero-downtime deployments with Kubernetes rolling update strategy
7. **Multi-platform Images**: ARM64 and AMD64 support for Apple Silicon compatibility

## Deployment Commands

```bash
# Initialize Terraform
cd infra/k8s
terraform init

# Deploy all components
terraform apply -auto-approve

# Access services
open http://localhost:30000  # Shop
open http://localhost:30200  # Admin
open http://localhost:30080  # Backend API

# Monitor with k9s
k9s -n shopizer

# View logs
kubectl logs -n shopizer -f deployment/shopizer-backend

# Check status
kubectl get pods,svc -n shopizer
```

## Resource Requirements

- **CPU**: ~2-3 cores (backend is CPU intensive during startup)
- **Memory**: ~2-3 GB
  - MySQL: ~400MB
  - Backend: ~512MB (configurable via JAVA_OPTS)
  - Shop Frontend: ~50MB
  - Admin Frontend: ~50MB
- **Storage**: 5Gi for MySQL data

## Startup Time

1. **MySQL**: ~30 seconds
2. **Shop/Admin Frontends**: ~10-15 seconds
3. **Backend**: ~4-5 minutes (includes database schema initialization)

Total deployment time: **~5-6 minutes** from terraform apply to all services ready.
