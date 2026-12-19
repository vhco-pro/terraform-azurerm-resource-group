resource "azurerm_resource_group" "resource_group" {
  name     = var.override_generated_name == null ? local.resource_group_name : var.override_generated_name
  location = var.location

  tags = {
    owner       = var.owner
    project     = var.project
    environment = local.env_short[var.environment]
    repo-name   = var.repo_name
    repo-path   = var.repo_path
    contact     = var.contact
    managed-by  = "terraform"
  }
}

resource "azurerm_management_lock" "management_lock_resource_group" {
  count      = var.lock == null ? 0 : 1
  name       = var.lock.name
  scope      = azurerm_resource_group.resource_group.id
  lock_level = var.lock.lock_level
  notes      = var.lock.notes
}

data "azuread_groups" "aad_groups" {
  count = length(var.role_assignments)

  display_names = [var.role_assignments[count.index].aad_group_name]
}

resource "azurerm_role_assignment" "role_assignment" {
  count = length(var.role_assignments)

  scope                = azurerm_resource_group.resource_group.id
  role_definition_name = var.role_assignments[count.index].role
  principal_id         = one(data.azuread_groups.aad_groups[count.index].object_ids)
}
