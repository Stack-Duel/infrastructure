module "scrum" {
  source = "../../modules/app-platform"

  environment_key       = "scrum"
  region_configurations = var.region_configurations
  primary_region_key    = var.primary_region_key
  client_region_key     = var.client_region_key

  resource_name_suffix = "01"

  enable_app_insights          = true
  log_workspace_daily_quota_gb = 0.15

  service_bus_queues = local.service_bus_queues

  enable_storage         = true
  storage_container_name = "avatars"

  container_min_replicas = 0
  container_max_replicas = 1

  container_registry_server   = "ghcr.io"
  container_registry_username = var.container_registry_username
  container_registry_password = var.container_registry_password

  extra_app_settings = merge(local.cors_app_settings, {
    "ConnectionStrings__DefaultConnection" = local.database_connection_string
    "Auth0__Domain"                        = var.auth0_domain
    "Auth0__Audience"                      = var.auth0_audience
    "Execution__Judge0__BaseUrl"           = "https://${var.judge0_host}"
    "Execution__Judge0__RapidApiHost"      = var.judge0_host
    "Execution__Judge0__ApiKey"            = var.judge0_api_key
  })

  container_app_jobs = {
    dbcheck = {
      args = ["database-check"]
    }
  }

  enable_key_vault                  = true
  key_vault_purge_protection        = false
  manage_key_vault_role_assignments = false

  enable_diagnostic_logging = true

  enable_budget     = true
  enable_alerts     = true
  subscription_id   = var.subscription_id
  budget_name       = "monthly-budget"
  budget_amount     = 5
  budget_start_date = "2026-12-01T00:00:00Z"
  budget_end_date   = "2036-12-01T00:00:00Z"
  budget_thresholds = [3, 5]
  contact_emails    = var.contact_emails
}
