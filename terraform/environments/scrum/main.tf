locals {
  service_bus_queues = [
    { name = "game-created" },
    { name = "game-time-expired" },
    { name = "problem-validation-job-continuation" },
    { name = "submission-created" },
    { name = "submission-job-continuation" },
    { name = "test-case-generation-job-completed" },
    { name = "test-case-generation-job-continuation" },
  ]

  database_connection_string = join(";", [
    "Host=${data.aiven_pg.server.service_host}",
    "Port=${data.aiven_pg.server.service_port}",
    "Database=defaultdb",
    "Username=${data.aiven_pg.server.service_username}",
    "Password=${data.aiven_pg.server.service_password}",
    "SslMode=Require",
  ])

  cors_app_settings = {
    for index, origin in var.web_origins : "Cors__AllowedOrigins__${index}" => origin
  }
}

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
