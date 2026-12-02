variable "db_password" {
  description = "PostgreSQL password for the local Task Manager database"
  type        = string
  sensitive   = true
  default     = "postgres"
}

variable "grafana_admin_user" {
  description = "Grafana admin username"
  type        = string
  default     = "admin"
}

variable "grafana_admin_password" {
  description = "Grafana admin password"
  type        = string
  sensitive   = true
  default     = "admin"
}

variable "db_external_port" {
  description = "Host port mapped to PostgreSQL (container port 5432)"
  type        = number
  default     = 5433
}
