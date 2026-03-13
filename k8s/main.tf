terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

resource "kubernetes_namespace" "shopizer" {
  metadata {
    name = var.namespace
  }
}

module "database" {
  source = "./modules/database"

  namespace           = kubernetes_namespace.shopizer.metadata[0].name
  mysql_root_password = var.mysql_root_password
  mysql_database      = var.mysql_database
  mysql_user          = var.mysql_user
  mysql_password      = var.mysql_password
}

module "backend" {
  source = "./modules/backend"

  namespace      = kubernetes_namespace.shopizer.metadata[0].name
  image          = var.backend_image
  mysql_host     = module.database.service_name
  mysql_port     = module.database.service_port
  mysql_database = var.mysql_database
  mysql_user     = var.mysql_user
  mysql_password = var.mysql_password
  backend_memory = var.backend_memory
  node_port      = 30080

  depends_on = [module.database]
}

module "shop_frontend" {
  source = "./modules/frontend"

  namespace = kubernetes_namespace.shopizer.metadata[0].name
  name      = "shopizer-shop"
  image     = var.shop_image
  node_port = 30000

  env_vars = {
    APP_BASE_URL = "http://localhost:30080"
    APP_MERCHANT = var.app_merchant
  }

  depends_on = [module.backend]
}

module "admin_frontend" {
  source = "./modules/frontend"

  namespace = kubernetes_namespace.shopizer.metadata[0].name
  name      = "shopizer-admin"
  image     = var.admin_image
  node_port = 30200

  env_vars = {
    APP_BASE_URL = "http://localhost:30080/api"
  }

  depends_on = [module.backend]
}
