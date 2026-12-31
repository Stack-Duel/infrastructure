variable "environment_key" {
  type        = string
  description = "Short environment identifier used in resource names, e.g. \"scrum\" or \"prod\". Not the Terraform Cloud workspace name."

  validation {
    condition     = can(regex("^[a-z0-9]{2,8}$", var.environment_key))
    error_message = "environment_key must be 2-8 lowercase alphanumeric characters. It goes into storage account and key vault names, which are length limited and reject uppercase."
  }
}

variable "region_configurations" {
  type = list(object({
    key            = string
    location       = string
    resource_group = string
  }))
}

variable "primary_region_key" {
  type        = string
  description = "Key (from region_configurations) of the region that hosts the API, database, storage, and App Insights."
}

variable "client_region_key" {
  type        = string
  description = "Key (from region_configurations) of the region that hosts the static web app client."
}

variable "resource_name_suffix" {
  type    = string
  default = "01"
}

variable "enable_app_insights" {
  type    = bool
  default = true
}

variable "daily_data_cap_in_gb" {
  type    = number
  default = 0.1
}

variable "log_workspace_daily_quota_gb" {
  description = "Daily limit for everything written to the log workspace, including container console logs. Collection stops until the next day once it is reached."
  type        = number
  default     = 1
}

variable "log_retention_in_days" {
  type    = number
  default = 30
}

variable "static_web_app_sku_tier" {
  type    = string
  default = "Free"
}

variable "static_web_app_sku_size" {
  type    = string
  default = "Free"
}

variable "enable_budget" {
  type    = bool
  default = true
}

variable "enable_alerts" {
  type    = bool
  default = true
}

variable "subscription_id" {
  type      = string
  sensitive = true
  default   = null
}

variable "budget_name" {
  type    = string
  default = "monthly-budget"
}

variable "budget_amount" {
  type    = number
  default = 5
}

variable "budget_start_date" {
  type    = string
  default = null
}

variable "budget_end_date" {
  type    = string
  default = null
}

variable "budget_thresholds" {
  type    = list(number)
  default = [3, 5]
}

variable "contact_emails" {
  type      = list(string)
  sensitive = true
  default   = []
}

variable "container_image" {
  type    = string
  default = "mcr.microsoft.com/k8se/quickstart:latest"
}

variable "container_cpu" {
  type    = number
  default = 0.25
}

variable "container_memory" {
  type    = string
  default = "0.5Gi"
}

variable "container_min_replicas" {
  type    = number
  default = 0
}

variable "container_max_replicas" {
  type    = number
  default = 1
}

variable "container_target_port" {
  type    = number
  default = 8080
}

variable "container_registry_server" {
  type    = string
  default = null
}

variable "container_registry_username" {
  type    = string
  default = null
}

variable "container_registry_password" {
  type      = string
  sensitive = true
  default   = null
}

variable "enable_storage" {
  type    = bool
  default = true
}

variable "storage_account_name_suffix" {
  type    = string
  default = "01"
}

variable "storage_container_name" {
  type    = string
  default = "uploads"
}

variable "enable_postgres" {
  type    = bool
  default = false
}

variable "postgres_admin_login" {
  type    = string
  default = "psqladmin"
}

variable "postgres_admin_password" {
  type      = string
  sensitive = true
  default   = null
}

variable "postgres_version" {
  type    = string
  default = "16"
}

variable "postgres_sku_name" {
  type    = string
  default = "B_Standard_B1ms"
}

variable "postgres_storage_mb" {
  type    = number
  default = 32768
}

variable "postgres_backup_retention_days" {
  type    = number
  default = 7
}

variable "postgres_zone" {
  type    = string
  default = "2"
}

variable "postgres_database_name" {
  type    = string
  default = "algowars"
}


variable "enable_service_bus" {
  type    = bool
  default = false
}

variable "service_bus_name_suffix" {
  type    = string
  default = "01"
}

variable "service_bus_sku" {
  type    = string
  default = "Standard"
}

variable "service_bus_message_ttl" {
  type    = string
  default = "P10675199DT2H48M5.4775807S"
}

variable "container_concurrent_requests" {
  description = "Concurrent requests one API replica handles before another is added. Used when Service Bus is on, because custom scale rules replace the default HTTP rule."
  type        = number
  default     = 10
}

variable "container_messages_per_replica" {
  description = "Waiting submission messages one API replica handles before another is added."
  type        = number
  default     = 8
}

variable "enable_container_app" {
  type    = bool
  default = true
}

variable "enable_static_web_app" {
  type    = bool
  default = true
}

variable "extra_tags" {
  type    = map(string)
  default = {}
}

variable "enable_key_vault" {
  type    = bool
  default = false
}

variable "key_vault_purge_protection" {
  type    = bool
  default = true
}

variable "enable_app_service" {
  type    = bool
  default = false
}

variable "app_service_sku_name" {
  type    = string
  default = "B1"
}

variable "app_service_dotnet_version" {
  type    = string
  default = "9.0"
}

variable "app_service_health_check_path" {
  type    = string
  default = "/api/v1/health"
}

variable "extra_app_settings" {
  type      = map(string)
  default   = {}
  sensitive = true
}

variable "app_service_health_check_eviction_minutes" {
  type    = number
  default = 2
}

variable "enable_diagnostic_logging" {
  type    = bool
  default = false
}

variable "enable_storage_access_logging" {
  type    = bool
  default = false
}

variable "manage_key_vault_role_assignments" {
  type    = bool
  default = true
}

variable "container_app_jobs" {
  description = "Container Apps Jobs sharing the jobs image. Key becomes part of the resource name, so keep it short. A null cron_expression makes the job manual."
  type = map(object({
    args                       = list(string)
    cron_expression            = optional(string)
    cpu                        = optional(number, 0.25)
    memory                     = optional(string, "0.5Gi")
    replica_timeout_in_seconds = optional(number, 1800)
    replica_retry_limit        = optional(number, 1)
  }))
  default = {}

  validation {
    condition = alltrue([
      for key in keys(var.container_app_jobs) :
      length("caj-sdjobs-${key}") <= 26
    ])
    error_message = "Container Apps Job names are capped at 32 characters. Shorten the job key."
  }
}
