variable "location" {
  type        = string
  description = "The Azure region for the resource group (e.g., 'westeurope', 'northeurope')"

  validation {
    condition     = can(regex("^[a-z]+$", var.location))
    error_message = "Location must be a valid Azure region name (lowercase, no spaces)."
  }
}

variable "environment" {
  type        = string
  description = "Enter one of the following values: acceptance, development, production, integration"
  default     = "development"

  validation {
    condition     = contains(["acceptance", "development", "integration", "production"], var.environment)
    error_message = "Environment must be one of: acceptance, development, production, integration."
  }
}

variable "project" {
  type        = string
  description = "Name of the project"

  validation {
    condition     = length(var.project) > 0 && length(var.project) <= 63
    error_message = "Project name must be between 1 and 63 characters."
  }
}

variable "override_generated_name" {
  type        = string
  description = "Overrides the default generated name"
  default     = null
}

variable "contact" {
  type        = string
  description = "Email of the project's main contact"
  default     = ""
}

variable "owner" {
  type        = string
  description = "Owner tag for the resource group."
  default     = "Team A"
}

variable "repo_name" {
  type        = string
  description = "The name of the repository the module is called from"
  default     = ""
}

variable "repo_path" {
  type        = string
  description = "The path of the repository the module is called from"
  default     = ""
}

variable "role_assignments" {
  type = list(object({
    role           = string
    aad_group_name = string
  }))
  default     = []
  description = "List of role assignments to apply to the resource group. Each entry specifies an Azure RBAC role and the entra group to assign it to."

  # Optional: Add example in description
  # Example: [{ role = "Contributor", aad_group_name = "ProjectTeam" }]
}

variable "lock" {
  type = object({
    name       = string
    lock_level = string
    notes      = string
  })
  default     = null
  description = "Manages a Management Lock which is scoped to a Resource Group. Lock Level specifies the Level to be used for this Lock. Possible values are CanNotDelete and ReadOnly. Changing this forces a new resource to be created. "

  validation {
    condition     = var.lock == null ? true : contains(["CanNotDelete", "ReadOnly"], var.lock.lock_level)
    error_message = "Lock level must be one of: CanNotDelete, ReadOnly."
  }
}
