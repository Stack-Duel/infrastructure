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
      version = "~> 5.16"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.14"
    }
  }
}
