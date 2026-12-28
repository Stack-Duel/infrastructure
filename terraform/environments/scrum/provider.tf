provider "azurerm" {
  features {}
}

provider "azapi" {}

provider "aiven" {
  api_token = var.aiven_api_token
}

provider "aiven" {
  alias     = "server"
  api_token = var.aiven_server_api_token
}
