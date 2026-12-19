# Azure resource group

Terraform and OpenTofu module for creating a resource group with standardized naming, tags, optional management locks and Azure role assignments for existing Entra groups.

## Example

The [example](example.d/) creates a resource group with an owner and project tag. Supply the subscription ID when deploying into Azure. Configure existing Entra group names and role assignments or an optional management lock when needed.

Automatic names follow `<project>-<environment>-<region>-rg`, with `acc`, `dev`, `int` and `prd` for the supported environments and `we` and `ne` for West Europe and North Europe. For another region, supply `override_generated_name`.

The `owner` tag defaults to the legacy value `Team A` and can be overridden. Existing inputs and outputs remain available. Role assignments use the existing Entra group object ID.

## Verification

Run `scripts/verify.sh` with the pinned tools declared in [`.tool-versions`](.tool-versions). Mock tests exercise generated names, tags, management locks and group role assignments under Terraform and OpenTofu.

Run `scripts/verify-emulator.sh` for the subscription-free resource group create, refresh, tag update and destroy lifecycle and the AzureRM role-assignment API test. The role test mocks only group discovery because AzureAD 3.10.0 requests Microsoft Graph beta while Floci AZ 0.20.0 implements Graph v1.0. Management locks are covered by mocked provider tests. Real directory lookups, lock behavior and RBAC enforcement require a disposable Azure subscription.

## License

[Apache-2.0](LICENSE).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3.0 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | >= 3.0, < 4.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 4.0, < 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azuread"></a> [azuread](#provider\_azuread) | >= 3.0, < 4.0 |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | >= 4.0, < 6.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_management_lock.management_lock_resource_group](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/management_lock) | resource |
| [azurerm_resource_group.resource_group](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [azurerm_role_assignment.role_assignment](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azuread_groups.aad_groups](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/data-sources/groups) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_contact"></a> [contact](#input\_contact) | Email of the project's main contact | `string` | `""` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Enter one of the following values: acceptance, development, production, integration | `string` | `"development"` | no |
| <a name="input_location"></a> [location](#input\_location) | The Azure region for the resource group (e.g., 'westeurope', 'northeurope') | `string` | n/a | yes |
| <a name="input_lock"></a> [lock](#input\_lock) | Manages a Management Lock which is scoped to a Resource Group. Lock Level specifies the Level to be used for this Lock. Possible values are CanNotDelete and ReadOnly. Changing this forces a new resource to be created. | <pre>object({<br/>    name       = string<br/>    lock_level = string<br/>    notes      = string<br/>  })</pre> | `null` | no |
| <a name="input_override_generated_name"></a> [override\_generated\_name](#input\_override\_generated\_name) | Overrides the default generated name | `string` | `null` | no |
| <a name="input_owner"></a> [owner](#input\_owner) | Owner tag for the resource group. | `string` | `"Team A"` | no |
| <a name="input_project"></a> [project](#input\_project) | Name of the project | `string` | n/a | yes |
| <a name="input_repo_name"></a> [repo\_name](#input\_repo\_name) | The name of the repository the module is called from | `string` | `""` | no |
| <a name="input_repo_path"></a> [repo\_path](#input\_repo\_path) | The path of the repository the module is called from | `string` | `""` | no |
| <a name="input_role_assignments"></a> [role\_assignments](#input\_role\_assignments) | List of role assignments to apply to the resource group. Each entry specifies an Azure RBAC role and the entra group to assign it to. | <pre>list(object({<br/>    role           = string<br/>    aad_group_name = string<br/>  }))</pre> | `[]` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_environment"></a> [environment](#output\_environment) | The environment of the Resource Group. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the Resource Group. |
| <a name="output_location"></a> [location](#output\_location) | The location of the Resource Group. |
| <a name="output_name"></a> [name](#output\_name) | The name of the Resource Group. |
| <a name="output_resource_group"></a> [resource\_group](#output\_resource\_group) | The Resource Group object name |
| <a name="output_tags"></a> [tags](#output\_tags) | The tags of the Resource Group. |
<!-- END_TF_DOCS -->
