mock_provider "azurerm" {}

variables {
  env                            = "test"
  product                        = "example"
  project                        = "sds"
  component                      = "ai"
  common_tags                    = { environment = "test" }
  create_ai_foundry              = false
  create_storage_account         = false
  cognitive_private_dns_zone_ids = []
}

run "no_policies_by_default" {
  command = plan

  providers = {
    azurerm             = azurerm
    azurerm.private_dns = azurerm
  }

  assert {
    condition     = length(azurerm_cognitive_account_rai_policy.rai_policy) == 0
    error_message = "No RAI policies should be created by default."
  }
}

run "policy_and_deployment_selection" {
  command = plan

  providers = {
    azurerm             = azurerm
    azurerm.private_dns = azurerm
  }

  variables {
    create_cognitive_account = true
    cognitive_account_kind   = "OpenAI"
    cognitive_account_sku    = "S0"
    cognitive_account_rai_policies = {
      custom = {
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
            name               = "Violence"
            filter_enabled     = false
            block_enabled      = false
            severity_threshold = "High"
            source             = "Completion"
          }
        ]
      }
    }
    cognitive_deployments = {
      custom   = { rai_policy_name = "custom" }
      existing = { rai_policy_name = "Microsoft.Default" }
      default  = {}
    }
  }

  override_resource {
    target = azurerm_cognitive_account.cognitive_account[0]
    values = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/example-rg/providers/Microsoft.CognitiveServices/accounts/example-account"
    }
  }

  assert {
    condition = (
      azurerm_cognitive_account_rai_policy.rai_policy["custom"].name == "custom" &&
      azurerm_cognitive_account_rai_policy.rai_policy["custom"].cognitive_account_id == azurerm_cognitive_account.cognitive_account[0].id &&
      azurerm_cognitive_account_rai_policy.rai_policy["custom"].base_policy_name == "Microsoft.Default" &&
      azurerm_cognitive_account_rai_policy.rai_policy["custom"].mode == "Blocking" &&
      azurerm_cognitive_account_rai_policy.rai_policy["custom"].tags == var.common_tags &&
      azurerm_cognitive_account_rai_policy.rai_policy["custom"].content_filter == var.cognitive_account_rai_policies["custom"].content_filters
    )
    error_message = "Policy settings, content filters and account association must be preserved."
  }

  assert {
    condition = (
      azurerm_cognitive_deployment.cognitive_deployment["custom"].rai_policy_name == "custom" &&
      azurerm_cognitive_deployment.cognitive_deployment["existing"].rai_policy_name == "Microsoft.Default" &&
      azurerm_cognitive_deployment.cognitive_deployment["default"].rai_policy_name == null
    )
    error_message = "Deployments must support custom, existing and omitted policy names."
  }
}

run "policies_require_cognitive_account" {
  command = plan

  providers = {
    azurerm             = azurerm
    azurerm.private_dns = azurerm
  }

  variables {
    cognitive_account_rai_policies = {
      invalid = {
        base_policy_name = "Microsoft.Default"
        content_filters = [{
          name               = "Hate"
          filter_enabled     = true
          block_enabled      = true
          severity_threshold = "High"
          source             = "Prompt"
        }]
      }
    }
  }

  expect_failures = [azurerm_cognitive_account_rai_policy.rai_policy["invalid"]]
}

run "empty_content_filters_rejected" {
  command = plan

  providers = {
    azurerm             = azurerm
    azurerm.private_dns = azurerm
  }

  variables {
    create_cognitive_account = true
    cognitive_account_kind   = "OpenAI"
    cognitive_account_rai_policies = {
      invalid = {
        base_policy_name = "Microsoft.Default"
        content_filters  = []
      }
    }
  }

  expect_failures = [var.cognitive_account_rai_policies]
}
