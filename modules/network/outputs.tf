output "vnet_id" {
  value = azurerm_virtual_network.vnet.id
}

output "vnet_name" {
  value = azurerm_virtual_network.vnet.name
}

output "subnet_ids" {
  value = { for tier, subnet in azurerm_subnet.tier : tier => subnet.id }
}

output "subnet_cidrs" {
  value = local.subnet_cidrs
}
