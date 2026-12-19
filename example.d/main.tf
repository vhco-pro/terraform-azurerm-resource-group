variable "subscription_id" {
  type        = string
  description = "Azure subscription ID."
}

variable "owner" {
  type        = string
  description = "Resource group owner tag."
  default     = "example-team"
}

variable "role_assignments" {
  type = list(object({
    role           = string
    aad_group_name = string
  }))
  default = []
}

variable "lock" {
  type = object({
    name       = string
    lock_level = string
    notes      = string
  })
  default = null
}

module "resource_group" {
  source = "../"

  location         = "westeurope"
  environment      = "development"
  project          = "example-platform"
  owner            = var.owner
  contact          = "platform@example.com"
  repo_name        = "platform"
  repo_path        = "terraform/example"
  lock             = var.lock
  role_assignments = var.role_assignments
}
