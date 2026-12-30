terraform {
  required_version = ">= 1.7.0"

  # Remote state in Azure Storage. Settings are passed at init time:
  #   terraform init -backend-config=backend/backend.hcl
  backend "azurerm" {}

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.117"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}
