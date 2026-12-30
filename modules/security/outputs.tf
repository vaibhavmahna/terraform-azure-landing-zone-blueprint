output "nsg_ids" {
  value = { for tier, nsg in azurerm_network_security_group.tier : tier => nsg.id }
}
