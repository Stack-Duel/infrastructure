locals {
  migration_job_connection_string = var.enable_migration_job && var.enable_postgres ? local.postgres_connection_string : var.migration_job_connection_string
}

resource "azurerm_container_app_job" "migrate" {
  count = var.enable_migration_job ? 1 : 0

  name                         = "caj-sdmigrate-${var.environment_key}-${var.primary_region_key}-${var.resource_name_suffix}"
  container_app_environment_id = azurerm_container_app_environment.api[0].id
  resource_group_name          = azurerm_resource_group.this[var.primary_region_key].name
  location                     = azurerm_resource_group.this[var.primary_region_key].location

  replica_timeout_in_seconds = var.migration_job_timeout_seconds
  replica_retry_limit        = 0

  manual_trigger_config {
    parallelism              = 1
    replica_completion_count = 1
  }

  identity {
    type = "SystemAssigned"
  }

  template {
    container {
      name   = "migrator"
      image  = var.migration_job_image
      cpu    = var.container_cpu
      memory = var.container_memory

      env {
        name  = "ASPNETCORE_ENVIRONMENT"
        value = "Production"
      }

      env {
        name        = "ConnectionStrings__DefaultConnection"
        secret_name = "connection-string"
      }
    }
  }

  secret {
    name  = "connection-string"
    value = local.migration_job_connection_string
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

    precondition {
      condition     = local.migration_job_connection_string != null
      error_message = "enable_migration_job needs a database: set enable_postgres, or pass migration_job_connection_string for an external server."
    }
  }

  tags = local.common_tags
}
