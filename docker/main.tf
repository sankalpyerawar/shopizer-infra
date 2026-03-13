terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "shopizer_network" {
  name = "shopizer-network"
}

resource "docker_volume" "mysql_data" {
  name = "mysql-data"
}

resource "docker_image" "mysql" {
  name = "mysql:8.0"
}

resource "docker_image" "backend" {
  name = "ghcr.io/${var.repo}/shopizer-backend:latest"
}

resource "docker_image" "shop_frontend" {
  name = "ghcr.io/sankalpyerawar/shopizer-shop-reactjs:latest"
}

resource "docker_image" "admin_frontend" {
  name = "ghcr.io/sankalpyerawar/shopizer-admin:latest"
}

resource "docker_container" "mysql" {
  name  = "shopizer-mysql"
  image = docker_image.mysql.image_id

  ports {
    internal = 3306
    external = 3306
  }

  env = [
    "MYSQL_ROOT_PASSWORD=${var.mysql_root_password}",
    "MYSQL_DATABASE=${var.mysql_database}",
    "MYSQL_USER=${var.mysql_user}",
    "MYSQL_PASSWORD=${var.mysql_password}"
  ]

  volumes {
    volume_name    = docker_volume.mysql_data.name
    container_path = "/var/lib/mysql"
  }

  networks_advanced {
    name = docker_network.shopizer_network.name
    aliases = ["mysql"]
  }

  healthcheck {
    test     = ["CMD", "mysqladmin", "ping", "-h", "localhost", "-uroot", "-proot"]
    interval = "10s"
    timeout  = "5s"
    retries  = 5
  }
}

resource "docker_container" "backend" {
  name  = "shopizer-backend"
  image = docker_image.backend.image_id

  ports {
    internal = 8080
    external = 8080
  }

  env = [
    "JAVA_OPTS=-Xmx${var.backend_memory}",
    "SPRING_DATASOURCE_URL=jdbc:mysql://mysql:3306/${var.mysql_database}?useUnicode=true&characterEncoding=UTF-8&serverTimezone=UTC",
    "SPRING_DATASOURCE_USERNAME=${var.mysql_user}",
    "SPRING_DATASOURCE_PASSWORD=${var.mysql_password}",
    "SPRING_JPA_HIBERNATE_DDL_AUTO=update"
  ]

  networks_advanced {
    name = docker_network.shopizer_network.name
    aliases = ["backend"]
  }

  depends_on = [docker_container.mysql]
}

resource "docker_container" "shop_frontend" {
  name  = "shopizer-shop-frontend"
  image = docker_image.shop_frontend.image_id

  ports {
    internal = 80
    external = 3000
  }

  env = [
    "APP_BASE_URL=http://localhost:8080",
    "APP_MERCHANT=${var.app_merchant}"
  ]

  networks_advanced {
    name = docker_network.shopizer_network.name
  }

  depends_on = [docker_container.backend]
}

resource "docker_container" "admin_frontend" {
  name  = "shopizer-admin-frontend"
  image = docker_image.admin_frontend.image_id

  ports {
    internal = 80
    external = 4200
  }

  env = [
    "APP_BASE_URL=http://localhost:8080/api"
  ]

  networks_advanced {
    name = docker_network.shopizer_network.name
  }

  depends_on = [docker_container.backend]
}
