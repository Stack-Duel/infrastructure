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
