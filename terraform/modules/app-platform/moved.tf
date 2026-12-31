moved {
  from = azurerm_container_app_environment.api
  to   = azurerm_container_app_environment.api[0]
}

moved {
  from = azurerm_container_app.api
  to   = azurerm_container_app.api[0]
}

moved {
  from = azurerm_static_web_app.client
  to   = azurerm_static_web_app.client[0]
}

moved {
  from = azurerm_servicebus_queue.this["game-created"]
  to   = azurerm_servicebus_queue.game_created
}

moved {
  from = azurerm_servicebus_queue.this["game-time-expired"]
  to   = azurerm_servicebus_queue.game_time_expired
}

moved {
  from = azurerm_servicebus_queue.this["problem-validation-job-continuation"]
  to   = azurerm_servicebus_queue.problem_validation_job_continuation
}

moved {
  from = azurerm_servicebus_queue.this["submission-created"]
  to   = azurerm_servicebus_queue.submission_created
}

moved {
  from = azurerm_servicebus_queue.this["submission-job-continuation"]
  to   = azurerm_servicebus_queue.submission_job_continuation
}

moved {
  from = azurerm_servicebus_queue.this["test-case-generation-job-completed"]
  to   = azurerm_servicebus_queue.test_case_generation_job_completed
}

moved {
  from = azurerm_servicebus_queue.this["test-case-generation-job-continuation"]
  to   = azurerm_servicebus_queue.test_case_generation_job_continuation
}
