variable "resource_group_name" {
  type    = string
  default = "rg-aks-factory-prod"
}

variable "location" {
  type    = string
  default = "westeurope"
}

variable "cluster_name" {
  type    = string
  default = "aks-factory-prod"
}

variable "registry_name" {
  type = string
}

variable "aks_subnet_id" {
  type = string
}

variable "admin_group_object_ids" {
  type = list(string)
}
