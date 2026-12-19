provider "azurerm" {
  features {}
  use_cli                         = false
  use_msi                         = false
  use_oidc                        = false
  environment                     = "stack"
  metadata_host                   = var.emulator_metadata_host
  subscription_id                 = var.subscription_id
  tenant_id                       = "00000000-0000-0000-0000-000000000002"
  client_id                       = "11111111-1111-1111-1111-111111111111"
  client_secret                   = "floci-az-dev-secret" # Public seeded emulator credential.
  resource_provider_registrations = "none"
}

provider "azuread" {
  use_cli       = false
  use_msi       = false
  use_oidc      = false
  environment   = "stack"
  metadata_host = var.emulator_metadata_host
  tenant_id     = "00000000-0000-0000-0000-000000000002"
  client_id     = "11111111-1111-1111-1111-111111111111"
  client_secret = "floci-az-dev-secret" # Public seeded emulator credential.
}
