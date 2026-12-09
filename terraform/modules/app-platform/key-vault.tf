data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "this" {
  count = var.enable_key_vault ? 1 : 0

  name                = "kv-sd-${var.environment_key}-${var.primary_region_key}-${var.resource_name_suffix}"
  location            = azurerm_resource_group.this[var.primary_region_key].location
  resource_group_name = azurerm_resource_group.this[var.primary_region_key].name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  rbac_authorization_enabled = true
  purge_protection_enabled   = var.key_vault_purge_protection
  soft_delete_retention_days = 7

  tags = local.common_tags
}

resource "azurerm_role_assignment" "key_vault_secrets_officer" {
  count = var.enable_key_vault && var.manage_key_vault_role_assignments ? 1 : 0

  scope                = azurerm_key_vault.this[0].id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_key_vault_secret" "postgres_admin_password" {
  count = var.enable_key_vault && var.enable_postgres ? 1 : 0

  name         = "postgres-admin-password"
  value        = coalesce(var.postgres_admin_password, one(random_password.postgres_admin[*].result))
  key_vault_id = azurerm_key_vault.this[0].id

  depends_on = [azurerm_role_assignment.key_vault_secrets_officer]
}
