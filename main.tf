locals {
  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

module "network" {
  source              = "./modules/network"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  environment         = var.environment
  vnet_cidr           = var.vnet_cidr
  tags                = local.tags
}

module "security" {
  source              = "./modules/security"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  environment         = var.environment
  subnet_ids          = module.network.subnet_ids
  subnet_cidrs        = module.network.subnet_cidrs
  tags                = local.tags
}

module "storage" {
  source              = "./modules/storage"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  environment         = var.environment
  vnet_id             = module.network.vnet_id
  data_subnet_id      = module.network.subnet_ids["data"]
  tags                = local.tags
}

module "hub" {
  source              = "./modules/hub"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  environment         = var.environment
  hub_vnet_cidr       = var.hub_vnet_cidr
  spoke_vnet_id       = module.network.vnet_id
  spoke_vnet_name     = module.network.vnet_name
  tags                = local.tags

  depends_on = [module.network]
}

module "identity" {
  source              = "./modules/identity"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  environment         = var.environment
  storage_account_id  = module.storage.storage_account_id
  tags                = local.tags
}

module "logging" {
  source              = "./modules/logging"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  environment         = var.environment
  retention_days      = var.log_retention_days
  nsg_ids             = module.security.nsg_ids
  storage_account_id  = module.storage.storage_account_id
  tags                = local.tags
}

module "governance" {
  source            = "./modules/governance"
  resource_group_id = azurerm_resource_group.rg.id
  allowed_locations = var.allowed_locations
}
