module "prod" {
  source = "../../modules/app-platform"

  environment_key       = "prod"
  region_configurations = var.region_configurations
  primary_region_key    = var.primary_region_key
  client_region_key     = var.client_region_key

  resource_name_suffix = "01"

  enable_app_insights = true

  enable_service_bus      = true
  service_bus_name_suffix = "01"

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

  enable_migration_job        = true
  container_registry_server   = var.container_registry_server
  container_registry_username = var.container_registry_username
  container_registry_password = var.container_registry_password

  enable_budget   = false
  enable_alerts   = false
  subscription_id = var.subscription_id
  contact_emails  = var.contact_emails
}
