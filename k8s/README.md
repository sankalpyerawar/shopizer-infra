# Kubernetes Deployment

Modular Terraform deployment for Kubernetes using Colima.

## Structure

```
infra/k8s/
├── main.tf              # Root configuration
├── variables.tf         # Input variables
├── outputs.tf           # Outputs
└── modules/
    ├── database/        # MySQL module
    ├── backend/         # Backend module
    └── frontend/        # Frontend module (reusable)
```

## Deploy All Services

```bash
./deploy-k8s.sh
```

## Deploy Individual Modules

### Database Only
```bash
cd infra/k8s
terraform apply -target=module.database
```

### Backend Only
```bash
terraform apply -target=module.backend
```

### Shop Frontend Only
```bash
terraform apply -target=module.shop_frontend
```

### Admin Frontend Only
```bash
terraform apply -target=module.admin_frontend
```

## Access Services

- **Backend**: http://localhost:30080
- **Shop**: http://localhost:30000
- **Admin**: http://localhost:30200

## Manage Deployment

```bash
# Check pods
kubectl get pods -n shopizer

# Check services
kubectl get svc -n shopizer

# View logs
kubectl logs -n shopizer -l app=shopizer-backend

# Destroy all
cd infra/k8s && terraform destroy
```

## Colima Management

```bash
# Start with Kubernetes
colima start --kubernetes --cpu 4 --memory 8

# Stop
colima stop

# Status
colima status
```
