variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "environment" { type = string }
variable "vnet_id" { type = string }
variable "data_subnet_id" { type = string }
variable "tags" { type = map(string) }
