variable "cluster_name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.29"
}

variable "subnet_id" {
  type = string
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "system_node_count" {
  type    = number
  default = 3
}

variable "system_vm_size" {
  type    = string
  default = "Standard_D4s_v5"
}

variable "system_min_count" {
  type    = number
  default = 3
}

variable "system_max_count" {
  type    = number
  default = 6
}

variable "workload_vm_size" {
  type    = string
  default = "Standard_D8s_v5"
}

variable "workload_min_count" {
  type    = number
  default = 2
}

variable "workload_max_count" {
  type    = number
  default = 20
}

variable "service_cidr" {
  type    = string
  default = "172.16.0.0/16"
}

variable "dns_service_ip" {
  type    = string
  default = "172.16.0.10"
}

variable "admin_group_object_ids" {
  type = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
