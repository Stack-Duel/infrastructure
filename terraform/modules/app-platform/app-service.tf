locals {
  postgres_connection_string = var.enable_postgres ? join(";", [
    "Host=${azurerm_postgresql_flexible_server.this[0].fqdn}",
    "Database=${var.postgres_database_name}",
    "Username=${var.postgres_admin_login}",
    "Password=${coalesce(var.postgres_admin_password, one(random_password.postgres_admin[*].result))}",
    "SslMode=Require",
  ]) : null

  wired_app_settings = merge(
    var.enable_postgres ? {
      "ConnectionStrings__DefaultConnection" = local.postgres_connection_string
    } : {},
    var.enable_storage ? {
      "AzureStorage__ConnectionString" = azurerm_storage_account.this[0].primary_connection_string
    } : {},
    var.enable_service_bus ? {
      "MessageBus__Transport"                         = "AzureServiceBus"
      "MessageBus__AzureServiceBus__ConnectionString" = azurerm_servicebus_namespace_authorization_rule.api[0].primary_connection_string
    } : {},
    var.enable_app_insights ? {
      "APPLICATIONINSIGHTS_CONNECTION_STRING" = azurerm_application_insights.api[0].connection_string
    } : {},
    var.enable_key_vault ? {
      "KeyVault__Uri" = azurerm_key_vault.this[0].vault_uri
    } : {},
    var.extra_app_settings
  )
}

resource "azurerm_service_plan" "api" {
  count = var.enable_app_service ? 1 : 0

  name                = "asp-sdapi-${var.environment_key}-${var.primary_region_key}-${var.resource_name_suffix}"
  location            = azurerm_resource_group.this[var.primary_region_key].location
  resource_group_name = azurerm_resource_group.this[var.primary_region_key].name
  os_type             = "Linux"
  sku_name            = var.app_service_sku_name

  tags = local.common_tags
}

resource "azurerm_linux_web_app" "api" {
  count = var.enable_app_service ? 1 : 0

  name                = "app-sdapi-${var.environment_key}-${var.primary_region_key}-${var.resource_name_suffix}"
  location            = azurerm_resource_group.this[var.primary_region_key].location
  resource_group_name = azurerm_resource_group.this[var.primary_region_key].name
  service_plan_id     = azurerm_service_plan.api[0].id

  https_only = true

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on                         = true
    ftps_state                        = "Disabled"
    minimum_tls_version               = "1.2"
    health_check_path                 = var.app_service_health_check_path
    health_check_eviction_time_in_min = var.app_service_health_check_eviction_minutes

    application_stack {
      dotnet_version = var.app_service_dotnet_version
    }
  }

  app_settings = merge(
    local.wired_app_settings,
    var.enable_app_insights ? {
      "ApplicationInsightsAgent_EXTENSION_VERSION" = "~3"
      "XDT_MicrosoftApplicationInsights_Mode"      = "recommended"
    } : {}
  )

  tags = local.common_tags
}

resource "azurerm_role_assignment" "api_key_vault_secrets_user" {
  count = var.enable_app_service && var.enable_key_vault ? 1 : 0

  scope                = azurerm_key_vault.this[0].id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_linux_web_app.api[0].identity[0].principal_id
}
