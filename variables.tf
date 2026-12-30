variable "location" {
  type        = string
  description = "Azure region for the deployment"
  default     = "canadacentral"
}

variable "environment" {
  type        = string
  description = "Deployment environment"
  default     = "prod"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "resource_group_name" {
  type        = string
  description = "Name of the resource group"
  default     = "rg-landingzone-prod"
}

variable "vnet_cidr" {
  type        = string
  description = "CIDR block for the virtual network"
  default     = "10.0.0.0/16"
}

variable "hub_vnet_cidr" {
  type        = string
  description = "CIDR block for the hub network. Must not overlap vnet_cidr"
  default     = "10.100.0.0/22"
}

variable "log_retention_days" {
  type        = number
  description = "Days to keep logs in Log Analytics"
  default     = 30
}

variable "allowed_locations" {
  type        = list(string)
  description = "Azure regions that resources in the landing zone may use"
  default     = ["canadacentral", "canadaeast"]
}
