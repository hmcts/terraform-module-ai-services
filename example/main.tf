module "ai" {
  source = "../"

  providers = {
    azurerm.private_dns = azurerm.private_dns
  }

  env         = var.env
  product     = "example"
  project     = "sds"
  component   = "ai"
  common_tags = { environment = var.env }

  key_vault_id                  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/example-rg/providers/Microsoft.KeyVault/vaults/example-kv"
  subnet_id                     = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/example-rg/providers/Microsoft.Network/virtualNetworks/example-vnet/subnets/example-subnet"
  enable_managed_network        = true
  create_cognitive_account      = true
  cognitive_account_kind        = "OpenAI"
  cognitive_account_sku         = "S0"
  create_content_safety_account = true

  cognitive_account_outbound_network_access_restricted = true
  cognitive_account_fqdns                              = ["examplestorage.blob.core.windows.net"]

  cognitive_account_rai_policies = {
    "example-policy" = {
      base_policy_name = "Microsoft.Default"
      mode             = "Blocking"
      content_filters = [
        {
          name               = "Hate"
          filter_enabled     = true
          block_enabled      = true
          severity_threshold = "Medium"
          source             = "Prompt"
        },
        {
          name               = "Hate"
          filter_enabled     = true
          block_enabled      = true
          severity_threshold = "Medium"
          source             = "Completion"
        }
      ]
    }
  }

  cognitive_deployments = {
    "gpt-5-mini" = {
      rai_policy_name = "example-policy"
    }
  }
}
