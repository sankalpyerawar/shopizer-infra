output "backend_url" {
  description = "Backend URL"
  value       = "http://localhost:${module.backend.node_port}"
}

output "shop_url" {
  description = "Shop Frontend URL"
  value       = "http://localhost:${module.shop_frontend.node_port}"
}

output "admin_url" {
  description = "Admin Frontend URL"
  value       = "http://localhost:${module.admin_frontend.node_port}"
}

output "namespace" {
  description = "Kubernetes namespace"
  value       = kubernetes_namespace.shopizer.metadata[0].name
}
