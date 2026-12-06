resource "azurerm_postgresql_flexible_server" "this" {
  count = var.enable_postgres ? 1 : 0

  name                = "psql-sdapi-${var.environment_key}-${var.primary_region_key}-${var.resource_name_suffix}"
  location            = azurerm_resource_group.this[var.primary_region_key].location
  resource_group_name = azurerm_resource_group.this[var.primary_region_key].name

  version                = var.postgres_version
  sku_name               = var.postgres_sku_name
  storage_mb             = var.postgres_storage_mb
  backup_retention_days  = var.postgres_backup_retention_days
  zone                   = var.postgres_zone
  administrator_login    = var.postgres_admin_login
  administrator_password = var.postgres_admin_password

  auto_grow_enabled             = false
  geo_redundant_backup_enabled  = false
  public_network_access_enabled = true
}

resource "azurerm_postgresql_flexible_server_database" "this" {
  count = var.enable_postgres ? 1 : 0

  name      = var.postgres_database_name
  server_id = azurerm_postgresql_flexible_server.this[0].id
  charset   = "UTF8"
  collation = "en_US.utf8"

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_postgresql_flexible_server_firewall_rule" "allow_azure_services" {
  count = var.enable_postgres ? 1 : 0

  name             = "allow-azure-services"
  server_id        = azurerm_postgresql_flexible_server.this[0].id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}
