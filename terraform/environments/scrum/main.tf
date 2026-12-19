module "scrum" {
  source = "../../modules/app-platform"

  environment_key       = "scrum"
  region_configurations = var.region_configurations
  primary_region_key    = var.primary_region_key
  client_region_key     = var.client_region_key

  resource_name_suffix = "01"

  enable_app_insights = true

  enable_service_bus      = true
  service_bus_name_suffix = "01"

  enable_storage         = true
  storage_container_name = "avatars"

  container_min_replicas = 0
  container_max_replicas = 1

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
