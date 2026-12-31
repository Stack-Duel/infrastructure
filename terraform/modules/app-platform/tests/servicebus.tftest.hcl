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

run "queue_settings_match_what_the_consumers_expect" {
  command = plan

  assert {
    condition = alltrue([for q in [
      azurerm_servicebus_queue.game_created,
      azurerm_servicebus_queue.game_time_expired,
      azurerm_servicebus_queue.problem_validation_job_continuation,
      azurerm_servicebus_queue.submission_created,
      azurerm_servicebus_queue.submission_job_continuation,
      azurerm_servicebus_queue.test_case_generation_job_completed,
      azurerm_servicebus_queue.test_case_generation_job_continuation,
    ] : q.lock_duration == "PT1M" && q.max_delivery_count == 10])
    error_message = "Every queue needs a one minute lock and 10 deliveries so the retry ladder behaves."
  }
}
