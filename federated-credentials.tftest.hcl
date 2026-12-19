mock_provider "azurerm" {
  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/fixture/providers/Microsoft.ManagedIdentity/userAssignedIdentities/fixture-gitops"
    }
  }
}

run "preserves_federated_subjects" {
  command = plan

  variables {
    base_resource_name = "fixture"
    purpose            = "gitops"
    oidc_issuer_url    = "https://issuer.example.com/"
    resource_group = {
      id       = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/fixture"
      name     = "fixture"
      location = "westeurope"
      tags     = {}
    }
    service_accounts = [{ name = "controller", namespace = "argocd" }]
    custom_subjects  = ["system:serviceaccount:argocd:controller", "system:serviceaccount:argocd:server"]
  }

  assert {
    condition     = length(azurerm_user_assigned_identity.user_assigned_identity) == 1
    error_message = "The workload identities should share one managed identity."
  }

  assert {
    condition = azurerm_user_assigned_identity.user_assigned_identity[0].name == "fixture-gitops-umi" && (
      azurerm_user_assigned_identity.user_assigned_identity[0].resource_group_name == var.resource_group.name
    )
    error_message = "The managed identity should keep the expected name and resource group."
  }

  assert {
    condition = toset(keys(azurerm_federated_identity_credential.federated_identity_credentials)) == toset([
      "system:serviceaccount:argocd:controller", "system:serviceaccount:argocd:server",
    ])
    error_message = "Each distinct service account should keep its existing Terraform resource address."
  }

  assert {
    condition = alltrue([
      for subject, credential in azurerm_federated_identity_credential.federated_identity_credentials :
      credential.subject == subject && credential.issuer == var.oidc_issuer_url && toset(credential.audience) == toset([var.audience])
    ])
    error_message = "Each credential should trust the requested issuer, audience and subject."
  }
}
