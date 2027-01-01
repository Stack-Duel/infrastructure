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

run "the_container_app_always_has_an_identity_to_authenticate_with" {
  command = plan

  assert {
    condition     = length(azurerm_container_app.api[0].identity) == 1
    error_message = "Without a managed identity DefaultAzureCredential has nothing to present and the app fails to start once a vault is configured."
  }

  assert {
    condition     = azurerm_container_app.api[0].identity[0].type == "SystemAssigned"
    error_message = "The identity must be system assigned so it is created and destroyed with the container app."
  }
}

run "a_contributor_only_subscription_can_still_create_the_vault" {
  command = plan

  variables {
    enable_key_vault                  = true
    manage_key_vault_role_assignments = false
  }

  assert {
    condition     = length(azurerm_key_vault.this) == 1
    error_message = "The vault itself needs no role assignment rights to create."
  }

  assert {
    condition     = length(azurerm_role_assignment.key_vault_secrets_officer) == 0
    error_message = "Writing a role assignment needs rights a Contributor identity does not have, so opting out must skip it entirely."
  }

  assert {
    condition     = length(azurerm_key_vault_secret.postgres_admin_password) == 0
    error_message = "An environment with no managed Postgres has no secret for Terraform to seed."
  }
}

run "an_environment_that_manages_its_own_roles_still_gets_the_officer_grant" {
  command = plan

  variables {
    enable_key_vault = true
  }

  assert {
    condition     = length(azurerm_role_assignment.key_vault_secrets_officer) == 1
    error_message = "The default must stay unchanged so production keeps seeding its Postgres password."
  }
}

run "purge_protection_can_be_waived_for_rebuildable_environments" {
  command = plan

  variables {
    enable_key_vault           = true
    key_vault_purge_protection = false
  }

  assert {
    condition     = azurerm_key_vault.this[0].purge_protection_enabled == false
    error_message = "A scrum vault must be purgeable or the next rebuild collides with a tenant reserved name."
  }
}

run "diagnostics_are_off_until_an_environment_opts_in" {
  command = plan

  variables {
    enable_key_vault = true
    enable_storage   = true
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.key_vault) == 0
    error_message = "Diagnostic ingestion costs money, so it must not switch on by default."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.service_bus) == 0
    error_message = "Diagnostic ingestion costs money, so it must not switch on by default."
  }
}

run "opting_in_wires_every_resource_to_the_workspace" {
  command = plan

  variables {
    enable_key_vault              = true
    enable_storage                = true
    enable_diagnostic_logging     = true
    enable_storage_access_logging = true
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.key_vault) == 1
    error_message = "Vault access is the audit trail that matters most once secrets live there."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.service_bus) == 1
    error_message = "Service Bus diagnostics should follow the same switch."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.storage_blob) == 1
    error_message = "Blob access logging should follow the same switch."
  }
}

run "blob_access_logging_is_separately_controlled" {
  command = plan

  variables {
    enable_storage            = true
    enable_diagnostic_logging = true
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.storage_blob) == 0
    error_message = "Every avatar fetch is a log line, so blob logging needs its own switch."
  }
}
