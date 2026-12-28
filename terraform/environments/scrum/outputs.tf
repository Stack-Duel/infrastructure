output "container_app_fqdn" {
  value = module.scrum.container_app_fqdn
}

output "static_web_app_default_hostname" {
  value = module.scrum.static_web_app_default_hostname
}

output "static_web_app_api_key" {
  value     = module.scrum.static_web_app_api_key
  sensitive = true
}

output "app_insights_connection_string" {
  value     = module.scrum.app_insights_connection_string
  sensitive = true
}

output "storage_account_name" {
  value = module.scrum.storage_account_name
}
output "aiven_pg_service_uri" {
  value     = data.aiven_pg.server.service_uri
  sensitive = true
}

output "service_bus_connection_string" {
  value     = module.scrum.service_bus_connection_string
  sensitive = true
}

output "container_app_principal_id" {
  value = module.scrum.container_app_principal_id
}

output "key_vault_name" {
  value = module.scrum.key_vault_name
}

output "key_vault_uri" {
  value = module.scrum.key_vault_uri
}
