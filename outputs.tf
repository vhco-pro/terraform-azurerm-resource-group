output "id" {
  value       = azurerm_resource_group.resource_group.id
  description = "The ID of the Resource Group."
}

output "name" {
  value       = azurerm_resource_group.resource_group.name
  description = "The name of the Resource Group."
}

output "location" {
  value       = azurerm_resource_group.resource_group.location
  description = "The location of the Resource Group."
}

output "resource_group" {
  value       = azurerm_resource_group.resource_group
  description = "The Resource Group object name"
}

output "tags" {
  value       = azurerm_resource_group.resource_group.tags
  description = "The tags of the Resource Group."
}

output "environment" {
  value       = var.environment
  description = "The environment of the Resource Group."
}