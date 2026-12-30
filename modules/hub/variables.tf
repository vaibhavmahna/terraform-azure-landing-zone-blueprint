variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "environment" { type = string }
variable "hub_vnet_cidr" { type = string }
variable "spoke_vnet_id" { type = string }
variable "spoke_vnet_name" { type = string }
variable "tags" { type = map(string) }
