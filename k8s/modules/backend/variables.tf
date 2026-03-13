variable "namespace" {
  type = string
}

variable "image" {
  type = string
}

variable "replicas" {
  type    = number
  default = 1
}

variable "mysql_host" {
  type = string
}

variable "mysql_port" {
  type = number
}

variable "mysql_database" {
  type = string
}

variable "mysql_user" {
  type = string
}

variable "mysql_password" {
  type      = string
  sensitive = true
}

variable "backend_memory" {
  type    = string
  default = "512m"
}

variable "node_port" {
  type    = number
  default = 30080
}
