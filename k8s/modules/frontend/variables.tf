variable "namespace" {
  type = string
}

variable "name" {
  type = string
}

variable "image" {
  type = string
}

variable "replicas" {
  type    = number
  default = 1
}

variable "node_port" {
  type = number
}

variable "env_vars" {
  type = map(string)
}
