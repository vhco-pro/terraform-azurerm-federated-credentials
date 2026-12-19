variable "subscription_id" {
  description = "The Azure subscription for this example."
  type        = string
}

variable "oidc_issuer_url" {
  description = "The issuer URL for your Kubernetes cluster."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the example resource group."
  type        = string
  default     = "example-workload-identity-rg"
}

variable "location" {
  description = "The Azure region to use for the resource group and identity."
  type        = string
  default     = "westeurope"
}

resource "azurerm_resource_group" "example" {
  name     = var.resource_group_name
  location = var.location
  tags     = { environment = "example" }
}

module "workload_identity" {
  source = "../"

  base_resource_name = "example"
  purpose            = "workload-identity"
  oidc_issuer_url    = var.oidc_issuer_url

  resource_group = {
    id       = azurerm_resource_group.example.id
    name     = azurerm_resource_group.example.name
    location = azurerm_resource_group.example.location
    tags     = azurerm_resource_group.example.tags
  }

  service_accounts = [
    { name = "application", namespace = "example" },
    { name = "worker", namespace = "example" },
  ]

  custom_subjects = ["system:serviceaccount:example:automation"]
}
