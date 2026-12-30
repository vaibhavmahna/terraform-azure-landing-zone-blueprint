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

output "hub_vnet_id" {
  value       = module.hub.hub_vnet_id
  description = "Hub virtual network ID"
}

output "log_analytics_workspace_id" {
  value       = module.logging.workspace_id
  description = "Central Log Analytics workspace ID"
}

output "app_identity_id" {
  value       = module.identity.app_identity_id
  description = "Managed identity for the app tier"
}
