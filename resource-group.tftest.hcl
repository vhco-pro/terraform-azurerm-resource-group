mock_provider "azurerm" {
  mock_resource "azurerm_resource_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/example-dev-we-rg"
    }
  }
}

mock_provider "azuread" {
  mock_data "azuread_groups" {
    defaults = { object_ids = ["00000000-0000-0000-0000-000000000003"] }
  }
}

run "defaults" {
  command = apply

  variables {
    location = "westeurope"
    project  = "example"
  }

  assert {
    condition     = output.name == "example-dev-we-rg" && output.environment == "development"
    error_message = "The default resource group name or environment changed."
  }
  assert {
    condition     = output.tags.owner == "Team A" && output.tags["managed-by"] == "terraform"
    error_message = "The default owner or management tag changed."
  }
  assert {
    condition     = length(azurerm_management_lock.management_lock_resource_group) == 0 && length(azurerm_role_assignment.role_assignment) == 0
    error_message = "Locks and role assignments must be opt-in."
  }
}

run "governance" {
  command = apply

  variables {
    location                = "northeurope"
    project                 = "example"
    environment             = "production"
    owner                   = "example-team"
    override_generated_name = "example-custom-rg"
    lock                    = { name = "prevent-deletion", lock_level = "CanNotDelete", notes = "Example lock" }
    role_assignments        = [{ role = "Reader", aad_group_name = "example-group" }]
  }
  assert {
    condition     = output.name == "example-custom-rg" && output.tags.owner == "example-team" && output.tags.environment == "prd"
    error_message = "The supplied name, owner and environment must be applied."
  }
  assert {
    condition     = azurerm_management_lock.management_lock_resource_group[0].lock_level == "CanNotDelete"
    error_message = "The requested management lock must be created."
  }
  assert {
    condition     = azurerm_role_assignment.role_assignment[0].principal_id == "00000000-0000-0000-0000-000000000003" && azurerm_role_assignment.role_assignment[0].role_definition_name == "Reader"
    error_message = "Role assignment must use the group's object ID and requested role."
  }
}
