# Azure federated credentials

Reusable Terraform and OpenTofu module for creating an Azure user-assigned managed identity and its federated identity credentials.
It accepts a resource group, an OIDC issuer URL and a list of Kubernetes service accounts or custom federation subjects. Each distinct subject receives its own federated credential on the shared managed identity.
The caller supplies any Azure role assignments required by their workload.

## Example

The [complete example](example.d/) creates a resource group and a managed identity for two Kubernetes service accounts, with an additional custom subject.
Supply your own subscription ID and Kubernetes OIDC issuer URL. The example uses Terraform's committed provider lock and requires Azure credentials only when deploying actual infrastructure.
For an existing identity, the current module interface does not implement that mode. Use the default user-assigned identity creation.

## Verification

Run `scripts/verify.sh` with Terraform and the tools declared in [`.tool-versions`](.tool-versions).
The script checks formatting, validation, generated documentation, lint rules, misconfigurations and a mocked provider test without connecting to an Azure backend.
The focused OpenTofu module check uses synthetic provider data as well. A passing mock test verifies module behavior, while Azure service behavior requires a supported emulator or a real subscription test.

Run `scripts/verify-emulator.sh` with Docker and the pinned Terraform version for API integration checks using [Floci AZ](https://github.com/floci-io/floci-az). The script applies the example, checks a no-change plan, changes the credential issuer, checks the refreshed state, and destroys the resources. It uses synthetic credentials and a disposable loopback emulator with local state. Actual Azure token exchange and workload behavior require a real subscription.

The GitHub workflow verifies the source before publishing versioned releases.

## License

[Apache-2.0](LICENSE).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 5.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 5.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_federated_identity_credential.federated_identity_credentials](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/federated_identity_credential) | resource |
| [azurerm_user_assigned_identity.user_assigned_identity](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/user_assigned_identity) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_audience"></a> [audience](#input\_audience) | The audience for the federated identity credential | `string` | `"api://AzureADTokenExchange"` | no |
| <a name="input_base_resource_name"></a> [base\_resource\_name](#input\_base\_resource\_name) | The base name for resources, e.g. 'myapp' | `string` | n/a | yes |
| <a name="input_custom_subjects"></a> [custom\_subjects](#input\_custom\_subjects) | Custom subject strings (use this for advanced scenarios or non-standard subjects) | `list(string)` | `[]` | no |
| <a name="input_custom_tags"></a> [custom\_tags](#input\_custom\_tags) | Additional tags for resources | `map(string)` | `null` | no |
| <a name="input_oidc_issuer_url"></a> [oidc\_issuer\_url](#input\_oidc\_issuer\_url) | The OIDC issuer URL from the AKS cluster | `string` | n/a | yes |
| <a name="input_purpose"></a> [purpose](#input\_purpose) | The purpose of the resources, e.g. 'keyvault-access' | `string` | n/a | yes |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | The resource group where resources will be created | <pre>object({<br/>    id       = string<br/>    name     = string<br/>    location = string<br/>    tags     = map(string)<br/>  })</pre> | n/a | yes |
| <a name="input_service_accounts"></a> [service\_accounts](#input\_service\_accounts) | List of Kubernetes service accounts to create federated credentials for | <pre>list(object({<br/>    name      = string<br/>    namespace = string<br/>  }))</pre> | `[]` | no |
| <a name="input_type_is_user_assigned_identity"></a> [type\_is\_user\_assigned\_identity](#input\_type\_is\_user\_assigned\_identity) | If true, create a user-assigned managed identity; if false, use an existing identity (not implemented yet) | `bool` | `true` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_object_id"></a> [object\_id](#output\_object\_id) | The Object ID of the User Assigned Identity. |
<!-- END_TF_DOCS -->
