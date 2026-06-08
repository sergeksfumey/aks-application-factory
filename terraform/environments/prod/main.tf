# =============================================================================
# Environment: Production
# Description: Cloud-Native Application Factory -- AKS + GitOps
# =============================================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tfstate-prod"
    storage_account_name = "stgtfstateprod001"
    container_name       = "tfstate"
    key                  = "aks-factory/prod.tfstate"
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

resource "azurerm_log_analytics_workspace" "main" {
  name                = "law-aks-factory-prod"
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  sku                 = "PerGB2018"
  retention_in_days   = 90
  tags                = local.tags
}

module "aks_cluster" {
  source                     = "../../modules/aks-cluster"
  cluster_name               = var.cluster_name
  resource_group_name        = azurerm_resource_group.main.name
  location                   = var.location
  kubernetes_version         = "1.29"
  subnet_id                  = var.aks_subnet_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  admin_group_object_ids     = var.admin_group_object_ids
  tags                       = local.tags
}

module "acr" {
  source                     = "../../modules/acr"
  registry_name              = var.registry_name
  resource_group_name        = azurerm_resource_group.main.name
  location                   = var.location
  kubelet_identity_object_id = module.aks_cluster.kubelet_identity_object_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  tags                       = local.tags
}

locals {
  tags = {
    environment = "prod"
    project     = "aks-application-factory"
    owner       = "platform-engineering-team"
  }
}
