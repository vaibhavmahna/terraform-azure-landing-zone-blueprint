locals {
  # Each tier gets its own /24 when the network is a /16
  subnet_cidrs = {
    web  = cidrsubnet(var.vnet_cidr, 8, 1)
    app  = cidrsubnet(var.vnet_cidr, 8, 2)
    data = cidrsubnet(var.vnet_cidr, 8, 3)
  }
}

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-landingzone-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [var.vnet_cidr]
  tags                = var.tags
}

resource "azurerm_subnet" "tier" {
  for_each = local.subnet_cidrs

  name                 = "snet-${each.key}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [each.value]

  # Lets the subnet's NSG rules apply to private endpoints
  private_endpoint_network_policies = "Enabled"
}
