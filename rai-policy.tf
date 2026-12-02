resource "azurerm_cognitive_account_rai_policy" "rai_policy" {
  for_each = var.cognitive_account_rai_policies

  name                 = each.key
  cognitive_account_id = one(azurerm_cognitive_account.cognitive_account[*].id)
  base_policy_name     = each.value.base_policy_name
  mode                 = each.value.mode
  tags                 = var.common_tags

  dynamic "content_filter" {
    for_each = each.value.content_filters
    content {
      name               = content_filter.value.name
      filter_enabled     = content_filter.value.filter_enabled
      block_enabled      = content_filter.value.block_enabled
      severity_threshold = content_filter.value.severity_threshold
      source             = content_filter.value.source
    }
  }

  lifecycle {
    precondition {
      condition     = var.create_cognitive_account
      error_message = "RAI policies require create_cognitive_account = true."
    }
  }
}
