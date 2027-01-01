resource "azurerm_servicebus_namespace" "this" {
  name                = "sbns-sd-${var.environment_key}-${var.primary_region_key}-01"
  location            = azurerm_resource_group.this[var.primary_region_key].location
  resource_group_name = azurerm_resource_group.this[var.primary_region_key].name
  sku                 = "Standard"

  tags = local.common_tags
}

resource "azurerm_servicebus_queue" "this" {
  for_each = { for queue in var.service_bus_queues : queue.name => queue }

  name                  = each.value.name
  namespace_id          = azurerm_servicebus_namespace.this.id
  lock_duration         = each.value.lock_duration
  max_delivery_count    = each.value.max_delivery_count
  max_size_in_megabytes = each.value.max_size_in_megabytes
}

resource "azurerm_servicebus_namespace_authorization_rule" "api" {
  name         = "api-send-listen"
  namespace_id = azurerm_servicebus_namespace.this.id

  listen = true
  send   = true
  manage = false
}

resource "azurerm_servicebus_namespace_authorization_rule" "scaler" {
  count = var.enable_container_app ? 1 : 0

  name         = "container-app-scaler"
  namespace_id = azurerm_servicebus_namespace.this.id

  listen = true
  send   = true
  manage = true
}
