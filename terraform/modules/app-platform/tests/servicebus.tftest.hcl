mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id       = "00000000-0000-0000-0000-00000000000a"
      object_id       = "00000000-0000-0000-0000-00000000000b"
      subscription_id = "00000000-0000-0000-0000-00000000000c"
      client_id       = "00000000-0000-0000-0000-00000000000d"
    }
  }
}


mock_provider "azapi" {}

mock_provider "random" {}

variables {
  environment_key    = "scrum"
  primary_region_key = "centralus"
  client_region_key  = "centralus"
  sql_admin_password = "not-used-in-tests"
  subscription_id    = "00000000-0000-0000-0000-000000000000"
  enable_budget      = false
  enable_alerts      = false

  service_bus_queues = [
    { name = "submission-created" },
    { name = "submission-job-continuation" },
  ]

  region_configurations = [{
    key            = "centralus"
    location       = "centralus"
    resource_group = "rg-aw-scrum-centralus-01"
  }]
}

run "the_namespace_follows_the_naming_pattern" {
  command = plan

  assert {
    condition     = azurerm_servicebus_namespace.this.name == "sbns-sd-scrum-centralus-01"
    error_message = "Namespace name does not follow the sd naming pattern."
  }
}

run "queues_use_the_defaults_unless_they_set_their_own_values" {
  command = plan

  variables {
    service_bus_queues = [
      { name = "submission-created" },
      { name = "submission-job-continuation", lock_duration = "PT5M", max_delivery_count = 3, max_size_in_megabytes = 1024 },
    ]
  }

  assert {
    condition = (
      azurerm_servicebus_queue.this["submission-created"].lock_duration == "PT1M" &&
      azurerm_servicebus_queue.this["submission-created"].max_delivery_count == 10 &&
      azurerm_servicebus_queue.this["submission-created"].max_size_in_megabytes == 5120
    )
    error_message = "A queue with only a name needs a one minute lock and 10 deliveries so the retry ladder behaves."
  }

  assert {
    condition = (
      azurerm_servicebus_queue.this["submission-job-continuation"].lock_duration == "PT5M" &&
      azurerm_servicebus_queue.this["submission-job-continuation"].max_delivery_count == 3 &&
      azurerm_servicebus_queue.this["submission-job-continuation"].max_size_in_megabytes == 1024
    )
    error_message = "A queue's own values must win over the defaults."
  }
}
