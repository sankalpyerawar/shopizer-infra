variable "namespace" {
  type    = string
  default = "shopizer"
}

variable "mysql_root_password" {
  type      = string
  default   = "root"
  sensitive = true
}

variable "mysql_database" {
  type    = string
  default = "SALESMANAGER"
}

variable "mysql_user" {
  type    = string
  default = "shopizer"
}

variable "mysql_password" {
  type      = string
  default   = "shopizer123"
  sensitive = true
}

variable "backend_memory" {
  type    = string
  default = "512m"
}

variable "backend_image" {
  type    = string
  default = "ghcr.io/sankalpyerawar/shopizer/shopizer-backend:latest"
}

variable "shop_image" {
  type    = string
  default = "ghcr.io/sankalpyerawar/shopizer-shop-reactjs:latest"
}

variable "admin_image" {
  type    = string
  default = "ghcr.io/sankalpyerawar/shopizer-admin:latest"
}

variable "app_merchant" {
  type    = string
  default = "DEFAULT"
}
