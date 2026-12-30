output "resource_group_name" {
  value       = azurerm_resource_group.rg.name
  description = "Resource group name"
}

output "vnet_id" {
  value       = module.network.vnet_id
  description = "Virtual network ID"
}

output "nsg_ids" {
  value       = module.security.nsg_ids
  description = "Network security group IDs by tier"
}

output "storage_account_name" {
  value       = module.storage.storage_account_name
  description = "Storage account name"
}

output "private_endpoint_ip" {
  value       = module.storage.private_endpoint_ip
  description = "Private IP address of the blob endpoint"
}
