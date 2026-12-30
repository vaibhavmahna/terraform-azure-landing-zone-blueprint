# Plans the configuration with mocked providers, so it runs in CI without an Azure account

mock_provider "azurerm" {}
mock_provider "random" {}

run "full_plan" {
  command = plan
}

run "storage_is_private" {
  command = plan

  module {
    source = "./modules/storage"
  }

  variables {
    resource_group_name = "rg-test"
    location            = "canadacentral"
    environment         = "dev"
    vnet_id             = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet"
    data_subnet_id      = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet/subnets/data"
    tags                = {}
  }

  assert {
    condition     = azurerm_storage_account.sa.public_network_access_enabled == false
    error_message = "Storage must not be reachable from the internet."
  }

  assert {
    condition     = azurerm_storage_account.sa.min_tls_version == "TLS1_2"
    error_message = "Storage must require TLS 1.2."
  }
}

run "tiers_only_accept_the_tier_in_front" {
  command = plan

  module {
    source = "./modules/security"
  }

  variables {
    resource_group_name = "rg-test"
    location            = "canadacentral"
    environment         = "dev"
    subnet_ids = {
      web  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet/subnets/web"
      app  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet/subnets/app"
      data = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet/subnets/data"
    }
    subnet_cidrs        = { web = "10.0.1.0/24", app = "10.0.2.0/24", data = "10.0.3.0/24" }
    tags                = {}
  }

  assert {
    condition     = one([for r in azurerm_network_security_group.tier["data"].security_rule : r.source_address_prefix if r.access == "Allow"]) == "10.0.2.0/24"
    error_message = "Only the app subnet may reach the data subnet."
  }

  assert {
    condition     = one([for r in azurerm_network_security_group.tier["app"].security_rule : r.source_address_prefix if r.access == "Allow"]) == "10.0.1.0/24"
    error_message = "Only the web subnet may reach the app subnet."
  }
}
