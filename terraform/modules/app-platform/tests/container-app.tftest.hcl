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
  subscription_id    = "00000000-0000-0000-0000-000000000000"
  enable_budget      = false
  enable_alerts      = false

  region_configurations = [{
    key            = "centralus"
    location       = "centralus"
    resource_group = "rg-sd-scrum-centralus-01"
  }]
}

run "the_container_receives_every_wired_setting" {
  command = plan

  variables {
    enable_container_app = true
    enable_postgres      = true
    enable_storage       = true
    enable_service_bus   = true
    enable_app_insights  = true
  }

  assert {
    condition = length(setsubtract(
      keys(local.wired_app_settings),
      [for env in azurerm_container_app.api[0].template[0].container[0].env : env.name]
    )) == 0
    error_message = "A setting the module computes never reached the container, so the API boots without it."
  }
}

run "credentials_reach_the_container_only_as_secret_references" {
  command = plan

  variables {
    enable_container_app = true
    enable_postgres      = true
    enable_storage       = true
    enable_service_bus   = true
    enable_app_insights  = true
  }

  assert {
    condition = alltrue([
      for env in azurerm_container_app.api[0].template[0].container[0].env :
      env.secret_name != null && env.secret_name != ""
      if can(regex("(?i)connection_?string|password|secret|api_?key", env.name))
    ])
    error_message = "A credential was set as a plain container env value, which exposes it in the revision definition."
  }

  assert {
    condition = length(setsubtract(
      values(local.container_app_secret_names),
      [for secret in azurerm_container_app.api[0].secret : secret.name]
    )) == 0
    error_message = "A secret env references a container app secret that was never declared, so the revision fails to start."
  }

  assert {
    condition = alltrue([
      for env in azurerm_container_app.api[0].template[0].container[0].env :
      env.secret_name == local.container_app_secret_names[env.name]
      if contains(keys(local.container_app_secret_names), env.name)
    ])
    error_message = "A credential env points at a different secret than the one declared for it, so the container reads the wrong value."
  }

  assert {
    condition = alltrue([
      for env in azurerm_container_app.api[0].template[0].container[0].env :
      env.value == local.container_app_plain_settings[env.name]
      if contains(keys(local.container_app_plain_settings), env.name)
    ])
    error_message = "A plain setting reached the container with a different value than the module computed."
  }

  assert {
    condition     = !contains(values(local.container_app_secret_names), "registry-password")
    error_message = "A setting derived the registry-password secret name, which would collide with the registry credential."
  }
}

run "the_api_gets_a_send_listen_rule_without_manage_rights" {
  command = plan

  variables {
    enable_service_bus = true
  }

  assert {
    condition     = azurerm_servicebus_namespace_authorization_rule.api[0].name == "api-send-listen"
    error_message = "The server reads a connection string for api-send-listen; renaming it breaks messaging."
  }

  assert {
    condition = alltrue([
      azurerm_servicebus_namespace_authorization_rule.api[0].send,
      azurerm_servicebus_namespace_authorization_rule.api[0].listen,
    ])
    error_message = "The API both publishes and consumes, so it needs send and listen."
  }

  assert {
    condition     = azurerm_servicebus_namespace_authorization_rule.api[0].manage == false
    error_message = "Manage rights hand the API control of the namespace it only needs to use."
  }
}

run "extra_settings_and_the_registry_login_reach_the_api_and_the_jobs" {
  command = plan

  variables {
    enable_container_app        = true
    container_registry_server   = "ghcr.io"
    container_registry_username = "octocat"
    container_registry_password = "example"

    container_app_jobs = {
      dbcheck = {
        args = ["database-check"]
      }
    }

    extra_app_settings = {
      "ConnectionStrings__DefaultConnection" = "Host=example"
      "Cors__AllowedOrigins__0"              = "https://example.com"
    }
  }

  assert {
    condition = alltrue([
      for container in [
        azurerm_container_app.api[0].template[0].container[0],
        azurerm_container_app_job.jobs["dbcheck"].template[0].container[0],
      ] :
      anytrue([
        for env in container.env :
        env.name == "ConnectionStrings__DefaultConnection" && env.secret_name == "setting-connectionstrings-defaultconnection"
      ])
    ])
    error_message = "The API and the jobs both need the database connection, as a secret reference."
  }

  assert {
    condition = anytrue([
      for env in azurerm_container_app.api[0].template[0].container[0].env :
      env.name == "Cors__AllowedOrigins__0" && env.value == "https://example.com"
    ])
    error_message = "The website origin never reached the API, so browsers would block every request."
  }

  assert {
    condition = (
      azurerm_container_app.api[0].registry[0].server == "ghcr.io" &&
      azurerm_container_app_job.jobs["dbcheck"].registry[0].server == "ghcr.io"
    )
    error_message = "The images are private, so the API and the jobs both need the registry login."
  }
}

run "app_service_agent_settings_stay_off_the_container" {
  command = plan

  variables {
    enable_container_app = true
    enable_app_insights  = true
  }

  assert {
    condition = length([
      for env in azurerm_container_app.api[0].template[0].container[0].env : env.name
      if startswith(env.name, "ApplicationInsightsAgent_") || startswith(env.name, "XDT_")
    ]) == 0
    error_message = "The App Insights agent only exists on App Service, so its settings do nothing in a container."
  }
}

run "the_log_workspace_has_a_daily_limit" {
  command = plan

  variables {
    enable_app_insights          = true
    log_workspace_daily_quota_gb = 0.15
  }

  assert {
    condition     = azurerm_log_analytics_workspace.api[0].daily_quota_gb == 0.15
    error_message = "Without a daily limit, a container stuck logging errors can run up a bill."
  }
}

run "waiting_submissions_wake_and_scale_the_api" {
  command = plan

  variables {
    enable_container_app = true
    enable_service_bus   = true
  }

  assert {
    condition = toset([
      for rule in azurerm_container_app.api[0].template[0].custom_scale_rule : rule.metadata.queueName
    ]) == toset(["submission-created", "submission-job-continuation"])
    error_message = "A queue without a scale rule is not read while the API is scaled to zero."
  }

  assert {
    condition     = length(setsubtract(local.container_app_scale_queues, keys(azurerm_servicebus_queue.this))) == 0
    error_message = "A scale rule watches a queue that does not exist."
  }

  assert {
    condition     = length(azurerm_container_app.api[0].template[0].http_scale_rule) == 1
    error_message = "Custom rules replace the default HTTP rule, so without this one requests cannot wake the API."
  }
}

run "the_api_only_scales_on_requests_without_service_bus" {
  command = plan

  variables {
    enable_container_app = true
    enable_service_bus   = false
  }

  assert {
    condition     = length(azurerm_container_app.api[0].template[0].custom_scale_rule) == 0
    error_message = "There is no queue to watch when Service Bus is off."
  }
}
