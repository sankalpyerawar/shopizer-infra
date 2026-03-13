resource "kubernetes_deployment" "backend" {
  wait_for_rollout = false
  
  metadata {
    name      = "shopizer-backend"
    namespace = var.namespace
  }

  spec {
    replicas = var.replicas

    selector {
      match_labels = {
        app = "shopizer-backend"
      }
    }

    template {
      metadata {
        labels = {
          app = "shopizer-backend"
        }
      }

      spec {
        container {
          name  = "backend"
          image = var.image

          port {
            container_port = 8080
          }

          env {
            name  = "JAVA_OPTS"
            value = "-Xmx${var.backend_memory}"
          }

          env {
            name  = "SPRING_DATASOURCE_URL"
            value = "jdbc:mysql://${var.mysql_host}:${var.mysql_port}/${var.mysql_database}?useUnicode=true&characterEncoding=UTF-8&serverTimezone=UTC"
          }

          env {
            name  = "SPRING_DATASOURCE_USERNAME"
            value = var.mysql_user
          }

          env {
            name  = "SPRING_DATASOURCE_PASSWORD"
            value = var.mysql_password
          }

          env {
            name  = "SPRING_JPA_HIBERNATE_DDL_AUTO"
            value = "update"
          }

          liveness_probe {
            http_get {
              path = "/actuator/health"
              port = 8080
            }
            initial_delay_seconds = 300
            period_seconds        = 30
          }

          readiness_probe {
            http_get {
              path = "/actuator/health"
              port = 8080
            }
            initial_delay_seconds = 180
            period_seconds        = 10
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "backend" {
  metadata {
    name      = "shopizer-backend"
    namespace = var.namespace
  }

  spec {
    selector = {
      app = "shopizer-backend"
    }

    port {
      port        = 8080
      target_port = 8080
      node_port   = var.node_port
    }

    type = "NodePort"
  }
}
