locals {
  container_app_secret_settings = {
    for key, value in local.wired_app_settings : key => value
    if can(regex("(?i)connection_?string|password|secret|api_?key", key))
  }

  container_app_plain_settings = {
    for key, value in local.wired_app_settings : key => value
    if !can(regex("(?i)connection_?string|password|secret|api_?key", key))
  }

  container_app_secret_names = {
    for key in keys(local.container_app_secret_settings) :
    key => format("setting-%s", trim(lower(replace(key, "/[^A-Za-z0-9]+/", "-")), "-"))
  }
}

resource "azurerm_container_app_environment" "api" {
  count = var.enable_container_app ? 1 : 0

  name                       = "cae-sdapi-${var.environment_key}-${var.primary_region_key}-${var.resource_name_suffix}"
  location                   = azurerm_resource_group.this[var.primary_region_key].location
  resource_group_name        = azurerm_resource_group.this[var.primary_region_key].name
  log_analytics_workspace_id = var.enable_app_insights ? azurerm_log_analytics_workspace.api[0].id : null

  tags = local.common_tags
}

resource "azurerm_container_app" "api" {
  count = var.enable_container_app ? 1 : 0

  name                         = "ca-sdapi-${var.environment_key}-${var.primary_region_key}-${var.resource_name_suffix}"
  container_app_environment_id = azurerm_container_app_environment.api[0].id
  resource_group_name          = azurerm_resource_group.this[var.primary_region_key].name
  revision_mode                = "Single"

  identity {
    type = "SystemAssigned"
  }

  template {
    min_replicas = var.container_min_replicas
    max_replicas = var.container_max_replicas

    http_scale_rule {
      name                = "http"
      concurrent_requests = 10
    }

    custom_scale_rule {
      name             = "submission-created"
      custom_rule_type = "azure-servicebus"
      metadata = {
        queueName    = azurerm_servicebus_queue.this["submission-created"].name
        messageCount = "8"
      }
      authentication {
        secret_name       = "service-bus-scaler"
        trigger_parameter = "connection"
      }
    }

    custom_scale_rule {
      name             = "submission-job-continuation"
      custom_rule_type = "azure-servicebus"
      metadata = {
        queueName    = azurerm_servicebus_queue.this["submission-job-continuation"].name
        messageCount = "8"
      }
      authentication {
        secret_name       = "service-bus-scaler"
        trigger_parameter = "connection"
      }
    }

    container {
      name   = "api"
      image  = var.container_image
      cpu    = var.container_cpu
      memory = var.container_memory

      dynamic "env" {
        for_each = local.container_app_plain_settings
        content {
          name  = env.key
          value = env.value
        }
      }

      dynamic "env" {
        for_each = local.container_app_secret_settings
        content {
          name        = env.key
          secret_name = local.container_app_secret_names[env.key]
        }
      }
    }
  }

  ingress {
    external_enabled = true
    target_port      = var.container_target_port
    transport        = "auto"

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  dynamic "secret" {
    for_each = var.container_registry_server != null ? [1] : []
    content {
      name  = "registry-password"
      value = var.container_registry_password
    }
  }

  dynamic "secret" {
    for_each = local.container_app_secret_settings
    content {
      name  = local.container_app_secret_names[secret.key]
      value = secret.value
    }
  }

  secret {
    name  = "service-bus-scaler"
    value = azurerm_servicebus_namespace_authorization_rule.scaler[0].primary_connection_string
  }

  dynamic "registry" {
    for_each = var.container_registry_server != null ? [1] : []
    content {
      server               = var.container_registry_server
      username             = var.container_registry_username
      password_secret_name = "registry-password"
    }
  }

  lifecycle {
    ignore_changes = [
      template[0].container[0].image,
      tags
    ]

    precondition {
      condition     = length(distinct(values(local.container_app_secret_names))) == length(local.container_app_secret_names)
      error_message = "Two app settings derive the same container app secret name. Rename one of the extra_app_settings keys."
    }
  }

  tags = local.common_tags
}
