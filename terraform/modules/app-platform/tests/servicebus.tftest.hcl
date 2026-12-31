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

run "queues_are_declared_for_every_message_type" {
  command = plan

  variables {
    enable_service_bus = true
  }

  assert {
    condition     = length(azurerm_servicebus_queue.this) == 7
    error_message = "Every message type needs a queue. A missing one fails silently at runtime."
  }

  assert {
    condition     = contains(keys(azurerm_servicebus_queue.this), "game-created")
    error_message = "game-created is missing, which is what broke the Discord announcements."
  }

  assert {
    condition     = azurerm_servicebus_namespace.this[0].name == "sbns-sd-scrum-centralus-01"
    error_message = "Namespace name does not follow the sd naming pattern."
  }
}

run "queue_settings_match_what_the_consumers_expect" {
  command = plan

  variables {
    enable_service_bus = true
  }

  assert {
    condition     = alltrue([for q in azurerm_servicebus_queue.this : q.lock_duration == "PT1M"])
    error_message = "Lock duration must stay at one minute."
  }

  assert {
    condition     = alltrue([for q in azurerm_servicebus_queue.this : q.max_delivery_count == 10])
    error_message = "Max delivery count must stay at 10 so the retry ladder behaves."
  }

  assert {
    condition     = alltrue([for q in azurerm_servicebus_queue.this : q.requires_session == false])
    error_message = "Sessions are not used and enabling them would break the consumers."
  }
}

run "service_bus_is_off_by_default" {
  command = plan

  variables {
    enable_container_app = false
  }

  assert {
    condition     = length(azurerm_servicebus_namespace.this) == 0
    error_message = "An environment that has not opted in should get no namespace."
  }

  assert {
    condition     = length(azurerm_servicebus_queue.this) == 0
    error_message = "An environment that has not opted in should get no queues."
  }
}
