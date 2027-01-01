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
  environment_key    = "prod"
  primary_region_key = "centralus"
  client_region_key  = "centralus"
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
    resource_group = "rg-sd-prod-centralus-01"
  }]
}

run "every_connection_string_is_wired_without_being_hand_set" {
  command = plan

  variables {
    enable_app_service    = true
    enable_postgres       = true
    enable_storage        = true
    enable_app_insights   = true
    enable_key_vault      = true
    enable_container_app  = false
    enable_static_web_app = false
  }

  assert {
    condition     = contains(keys(azurerm_linux_web_app.api[0].app_settings), "ConnectionStrings__DefaultConnection")
    error_message = "The database connection string must come from terraform, not from a human."
  }

  assert {
    condition     = contains(keys(azurerm_linux_web_app.api[0].app_settings), "AzureStorage__ConnectionString")
    error_message = "The storage connection string must come from terraform."
  }

  assert {
    condition     = contains(keys(azurerm_linux_web_app.api[0].app_settings), "MessageBus__AzureServiceBus__ConnectionString")
    error_message = "The Service Bus connection string must come from terraform."
  }

  assert {
    condition     = contains(keys(azurerm_linux_web_app.api[0].app_settings), "APPLICATIONINSIGHTS_CONNECTION_STRING")
    error_message = "App Insights must be wired or the API reports no telemetry."
  }

  assert {
    condition     = azurerm_linux_web_app.api[0].site_config[0].always_on == true
    error_message = "Always On must stay on; the message consumers only attach at startup."
  }
}

run "settings_are_omitted_when_their_resource_is_not_enabled" {
  command = plan

  variables {
    enable_app_service    = true
    enable_postgres       = false
    enable_storage        = false
    enable_app_insights   = false
    enable_key_vault      = false
    enable_container_app  = false
    enable_static_web_app = false
  }

  assert {
    condition = toset(keys(azurerm_linux_web_app.api[0].app_settings)) == toset([
      "MessageBus__Transport",
      "MessageBus__AzureServiceBus__ConnectionString",
    ])
    error_message = "Without optional resources, the app should only get its Service Bus settings."
  }
}
