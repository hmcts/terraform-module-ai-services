terraform {
  required_providers {
    azurerm = {
      source                = "hashicorp/azurerm"
      version               = ">= 4.0, < 6.0"
      configuration_aliases = [azurerm.private_dns]
    }
  }
}
