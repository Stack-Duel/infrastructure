locals {
  container_app_job_secret_names = {
    for key in keys(local.container_app_secret_settings) :
    key => format("setting-%s", trim(lower(replace(key, "/[^A-Za-z0-9]+/", "-")), "-"))
  }
}

resource "azurerm_container_app_job" "jobs" {
  for_each = var.enable_container_app ? var.container_app_jobs : {}

  name                         = "caj-sdjobs-${each.key}-${var.environment_key}"
  container_app_environment_id = azurerm_container_app_environment.api[0].id
  resource_group_name          = azurerm_resource_group.this[var.primary_region_key].name
  location                     = azurerm_resource_group.this[var.primary_region_key].location

  replica_timeout_in_seconds = each.value.replica_timeout_in_seconds
  replica_retry_limit        = each.value.replica_retry_limit

  identity {
    type = "SystemAssigned"
  }

  dynamic "manual_trigger_config" {
    for_each = each.value.cron_expression == null ? [1] : []
    content {
      parallelism              = 1
      replica_completion_count = 1
    }
  }

  dynamic "schedule_trigger_config" {
    for_each = each.value.cron_expression == null ? [] : [1]
    content {
      cron_expression          = each.value.cron_expression
      parallelism              = 1
      replica_completion_count = 1
    }
  }

  template {
    container {
      name   = "job"
      image  = var.container_image
      args   = each.value.args
      cpu    = each.value.cpu
      memory = each.value.memory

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
          secret_name = local.container_app_job_secret_names[env.key]
        }
      }
    }
  }

  dynamic "secret" {
    for_each = local.container_app_secret_settings
    content {
      name  = local.container_app_job_secret_names[secret.key]
      value = secret.value
    }
  }

  dynamic "secret" {
    for_each = var.container_registry_server != null ? [1] : []
    content {
      name  = "registry-password"
      value = var.container_registry_password
    }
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
  }

  tags = local.common_tags
}
