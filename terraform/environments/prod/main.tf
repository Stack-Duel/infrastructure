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

  enable_postgres         = true
  postgres_admin_login    = "psqladmin"
  postgres_admin_password = var.postgres_admin_password

  enable_container_app  = false
  enable_static_web_app = false

  enable_budget   = false
  enable_alerts   = false
  subscription_id = var.subscription_id
  contact_emails  = var.contact_emails
}
