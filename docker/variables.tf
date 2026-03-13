variable "repo" {
  description = "GitHub repository path (e.g., 'sankalpyerawar/shopizer')"
  type        = string
}

variable "mysql_root_password" {
  description = "MySQL root password"
  type        = string
  default     = "root"
  sensitive   = true
}

variable "mysql_database" {
  description = "MySQL database name"
  type        = string
  default     = "SALESMANAGER"
}

variable "mysql_user" {
  description = "MySQL user"
  type        = string
  default     = "shopizer"
}

variable "mysql_password" {
  description = "MySQL password"
  type        = string
  default     = "shopizer123"
  sensitive   = true
}

variable "backend_memory" {
  description = "Backend JVM memory limit"
  type        = string
  default     = "512m"
}

variable "app_merchant" {
  description = "Application merchant name"
  type        = string
  default     = "DEFAULT"
}
