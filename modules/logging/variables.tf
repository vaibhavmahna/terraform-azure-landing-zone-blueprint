variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "environment" { type = string }
variable "retention_days" { type = number }
variable "nsg_ids" { type = map(string) }
variable "storage_account_id" { type = string }
variable "tags" { type = map(string) }
