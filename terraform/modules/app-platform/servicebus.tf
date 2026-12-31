resource "azurerm_servicebus_namespace" "this" {
  name                = "sbns-sd-${var.environment_key}-${var.primary_region_key}-01"
  location            = azurerm_resource_group.this[var.primary_region_key].location
  resource_group_name = azurerm_resource_group.this[var.primary_region_key].name
  sku                 = "Standard"

  tags = local.common_tags
}

resource "azurerm_servicebus_queue" "game_created" {
  name                  = "game-created"
  namespace_id          = azurerm_servicebus_namespace.this.id
  lock_duration         = "PT1M"
  max_delivery_count    = 10
  max_size_in_megabytes = 5120
}

resource "azurerm_servicebus_queue" "game_time_expired" {
  name                  = "game-time-expired"
  namespace_id          = azurerm_servicebus_namespace.this.id
  lock_duration         = "PT1M"
  max_delivery_count    = 10
  max_size_in_megabytes = 5120
}

resource "azurerm_servicebus_queue" "problem_validation_job_continuation" {
  name                  = "problem-validation-job-continuation"
  namespace_id          = azurerm_servicebus_namespace.this.id
  lock_duration         = "PT1M"
  max_delivery_count    = 10
  max_size_in_megabytes = 5120
}

resource "azurerm_servicebus_queue" "submission_created" {
  name                  = "submission-created"
  namespace_id          = azurerm_servicebus_namespace.this.id
  lock_duration         = "PT1M"
  max_delivery_count    = 10
  max_size_in_megabytes = 5120
}

resource "azurerm_servicebus_queue" "submission_job_continuation" {
  name                  = "submission-job-continuation"
  namespace_id          = azurerm_servicebus_namespace.this.id
  lock_duration         = "PT1M"
  max_delivery_count    = 10
  max_size_in_megabytes = 5120
}

resource "azurerm_servicebus_queue" "test_case_generation_job_completed" {
  name                  = "test-case-generation-job-completed"
  namespace_id          = azurerm_servicebus_namespace.this.id
  lock_duration         = "PT1M"
  max_delivery_count    = 10
  max_size_in_megabytes = 5120
}

resource "azurerm_servicebus_queue" "test_case_generation_job_continuation" {
  name                  = "test-case-generation-job-continuation"
  namespace_id          = azurerm_servicebus_namespace.this.id
  lock_duration         = "PT1M"
  max_delivery_count    = 10
  max_size_in_megabytes = 5120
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
