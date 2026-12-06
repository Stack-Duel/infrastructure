output "app_insights_connection_string" {
  value     = module.prod.app_insights_connection_string
  sensitive = true
}

output "postgres_fqdn" {
  value = module.prod.postgres_fqdn
}

output "storage_account_name" {
  value = module.prod.storage_account_name
}

output "storage_account_primary_connection_string" {
  value     = module.prod.storage_account_primary_connection_string
  sensitive = true
}

output "postgres_admin_password" {
  value     = module.prod.postgres_admin_password
  sensitive = true
}

output "api_default_hostname" {
  value = module.prod.api_default_hostname
}
