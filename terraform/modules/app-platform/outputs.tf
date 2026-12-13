output "resource_group_names" {
  value = { for k, rg in azurerm_resource_group.this : k => rg.name }
}

output "resource_group_locations" {
  value = { for k, rg in azurerm_resource_group.this : k => rg.location }
}

output "resource_group_ids" {
  value = { for k, rg in azurerm_resource_group.this : k => rg.id }
}

output "container_app_id" {
  value = one(azurerm_container_app.api[*].id)
}

output "container_app_fqdn" {
  value = one(azurerm_container_app.api[*].latest_revision_fqdn)
}

output "static_web_app_default_hostname" {
  value = one(azurerm_static_web_app.client[*].default_host_name)
}

output "static_web_app_api_key" {
  value     = one(azurerm_static_web_app.client[*].api_key)
  sensitive = true
}

output "app_insights_connection_string" {
  value     = var.enable_app_insights ? azurerm_application_insights.api[0].connection_string : null
  sensitive = true
}

output "postgres_fqdn" {
  value = var.enable_postgres ? azurerm_postgresql_flexible_server.this[0].fqdn : null
}

output "storage_account_name" {
  value = var.enable_storage ? azurerm_storage_account.this[0].name : null
}

output "storage_account_primary_connection_string" {
  value     = var.enable_storage ? azurerm_storage_account.this[0].primary_connection_string : null
  sensitive = true
}
output "postgres_admin_password" {
  value     = var.enable_postgres ? coalesce(var.postgres_admin_password, one(random_password.postgres_admin[*].result)) : null
  sensitive = true
}

output "key_vault_id" {
  value = var.enable_key_vault ? azurerm_key_vault.this[0].id : null
}

output "key_vault_uri" {
  value = var.enable_key_vault ? azurerm_key_vault.this[0].vault_uri : null
}

output "api_default_hostname" {
  value = var.enable_app_service ? azurerm_linux_web_app.api[0].default_hostname : null
}

output "api_principal_id" {
  value = var.enable_app_service ? azurerm_linux_web_app.api[0].identity[0].principal_id : null
}

output "service_bus_connection_string" {
  value     = var.enable_service_bus ? azurerm_servicebus_namespace_authorization_rule.api[0].primary_connection_string : null
  sensitive = true
}

output "container_app_principal_id" {
  value = one(azurerm_container_app.api[*].identity[0].principal_id)
}

output "key_vault_name" {
  value = var.enable_key_vault ? azurerm_key_vault.this[0].name : null
}

output "migration_job_name" {
  value = one(azurerm_container_app_job.migrate[*].name)
}

output "migration_job_principal_id" {
  value = one(azurerm_container_app_job.migrate[*].identity[0].principal_id)
}
