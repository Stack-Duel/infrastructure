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
}

module "prod" {
  source = "../../modules/app-platform"

  environment_key       = "prod"
  region_configurations = var.region_configurations
  primary_region_key    = var.primary_region_key
  client_region_key     = var.client_region_key

  resource_name_suffix = "01"

  enable_app_insights = true

  service_bus_queues = local.service_bus_queues

  enable_storage         = true
  storage_container_name = "uploads"

  enable_postgres      = true
  postgres_admin_login = "psqladmin"

  enable_key_vault = true

  enable_app_service         = true
  app_service_sku_name       = "B1"
  app_service_dotnet_version = "11.0"

  enable_container_app  = false
  enable_static_web_app = false

  enable_budget   = false
  enable_alerts   = false
  subscription_id = var.subscription_id
  contact_emails  = var.contact_emails
}
