locals {
  diagnostics_enabled = var.enable_diagnostic_logging && var.enable_app_insights
}

resource "azurerm_monitor_diagnostic_setting" "key_vault" {
  count = local.diagnostics_enabled && var.enable_key_vault ? 1 : 0

  name                       = "send-to-log-analytics"
  target_resource_id         = azurerm_key_vault.this[0].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.api[0].id

  enabled_log {
    category_group = "allLogs"
  }
}

resource "azurerm_monitor_diagnostic_setting" "service_bus" {
  count = local.diagnostics_enabled && var.enable_service_bus ? 1 : 0

  name                       = "send-to-log-analytics"
  target_resource_id         = azurerm_servicebus_namespace.this[0].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.api[0].id

  enabled_log {
    category_group = "allLogs"
  }
}

resource "azurerm_monitor_diagnostic_setting" "storage_blob" {
  count = local.diagnostics_enabled && var.enable_storage && var.enable_storage_access_logging ? 1 : 0

  name                       = "send-to-log-analytics"
  target_resource_id         = "${azurerm_storage_account.this[0].id}/blobServices/default"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.api[0].id

  enabled_log {
    category_group = "allLogs"
  }
}
