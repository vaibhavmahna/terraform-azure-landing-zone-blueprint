locals {
  # Who may reach each tier on 443. Everything else inbound is denied.
  allowed_sources = {
    web  = "Internet"
    app  = var.subnet_cidrs["web"]
    data = var.subnet_cidrs["app"]
  }
}

resource "azurerm_network_security_group" "tier" {
  for_each = local.allowed_sources

  name                = "nsg-${each.key}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "AllowHttpsInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = each.value
    destination_address_prefix = var.subnet_cidrs[each.key]
  }

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "tier" {
  for_each = local.allowed_sources

  subnet_id                 = var.subnet_ids[each.key]
  network_security_group_id = azurerm_network_security_group.tier[each.key].id
}
