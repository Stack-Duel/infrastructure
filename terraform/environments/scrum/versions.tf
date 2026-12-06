terraform {
  cloud {
    organization = "stackduel"
    workspaces {
      name = "Scrum"
    }
  }

  required_version = ">= 1.17.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.64"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.14"
    }
    aiven = {
      source  = "aiven/aiven"
      version = "~> 4.0"
    }
  }
}
