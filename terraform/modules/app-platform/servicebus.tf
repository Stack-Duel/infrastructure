locals {
  service_bus_queue_names = [
    "game-created",
    "game-time-expired",
    "problem-validation-job-continuation",
    "submission-created",
    "submission-job-continuation",
    "test-case-generation-job-completed",
    "test-case-generation-job-continuation",
  ]

  service_bus_queues = var.enable_service_bus ? toset(local.service_bus_queue_names) : toset([])
}

resource "azurerm_servicebus_namespace" "this" {
  count = var.enable_service_bus ? 1 : 0

  name                = "sbns-sd-${var.environment_key}-${var.primary_region_key}-${var.service_bus_name_suffix}"
  location            = azurerm_resource_group.this[var.primary_region_key].location
  resource_group_name = azurerm_resource_group.this[var.primary_region_key].name
  sku                 = var.service_bus_sku

  tags = local.common_tags
}

resource "azurerm_servicebus_queue" "this" {
  for_each = local.service_bus_queues

  name         = each.value
  namespace_id = azurerm_servicebus_namespace.this[0].id

  lock_duration                        = "PT1M"
  max_delivery_count                   = 10
  max_size_in_megabytes                = 5120
  default_message_ttl                  = var.service_bus_message_ttl
  partitioning_enabled                 = false
  requires_session                     = false
  requires_duplicate_detection         = false
  dead_lettering_on_message_expiration = false
}

resource "azurerm_servicebus_namespace_authorization_rule" "api" {
  count = var.enable_service_bus ? 1 : 0

  name         = "api-send-listen"
  namespace_id = azurerm_servicebus_namespace.this[0].id

  listen = true
  send   = true
  manage = false
}

resource "azurerm_servicebus_namespace_authorization_rule" "scaler" {
  count = var.enable_service_bus && var.enable_container_app ? 1 : 0

  name         = "container-app-scaler"
  namespace_id = azurerm_servicebus_namespace.this[0].id

  listen = true
  send   = true
  manage = true
}
