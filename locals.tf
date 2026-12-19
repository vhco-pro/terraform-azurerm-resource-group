locals {
  env_short = {
    acceptance  = "acc"
    development = "dev"
    integration = "int"
    production  = "prd"
  }
  region_short = {
    "northeurope" = "ne"
    "westeurope"  = "we"
  }

  resource_group_name = "${var.project}-${local.env_short[var.environment]}-${local.region_short[var.location]}-rg"
}
