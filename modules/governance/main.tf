# Built-in Azure Policy definitions, assigned to the landing zone resource group
locals {
  definitions = "/providers/Microsoft.Authorization/policyDefinitions"
}

# Denies resources outside the approved regions
resource "azurerm_resource_group_policy_assignment" "allowed_locations" {
  name                 = "allowed-locations"
  resource_group_id    = var.resource_group_id
  policy_definition_id = "${local.definitions}/e56962a6-4747-49cd-b67b-bf8b01975c4c"

  parameters = jsonencode({
    listOfAllowedLocations = { value = var.allowed_locations }
  })
}

# Reports storage accounts that accept unencrypted traffic
resource "azurerm_resource_group_policy_assignment" "secure_transfer" {
  name                 = "storage-secure-transfer"
  resource_group_id    = var.resource_group_id
  policy_definition_id = "${local.definitions}/404c3081-a854-4457-ae30-26a93ef643f9"
}
