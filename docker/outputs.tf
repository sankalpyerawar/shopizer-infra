output "backend_url" {
  description = "Backend API URL"
  value       = "http://localhost:8080"
}

output "shop_frontend_url" {
  description = "Shop Frontend URL"
  value       = "http://localhost:3000"
}

output "admin_frontend_url" {
  description = "Admin Frontend URL"
  value       = "http://localhost:4200"
}

output "mysql_url" {
  description = "MySQL connection"
  value       = "mysql://${var.mysql_user}:${var.mysql_password}@localhost:3306/${var.mysql_database}"
  sensitive   = true
}
