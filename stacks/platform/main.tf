# What the PLATFORM account of one environment runs, on top of what the landing zone gave it
# (accounts, shared VPC, state bucket):
#   - the platform EKS cluster that hosts the hub ArgoCD, which manages this environment's product clusters
#   - the container registry for this environment (one registry per environment; same repository names everywhere)
#   - platform secret containers and the CI identity
# All modules come from the central library, pinned to a release tag.

terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }
}

locals {
  tags = merge(var.tags, { managed-by = "terraform", environment = var.environment })
}

# The hub cluster. It runs the platform's control tools, not product workloads.
module "cluster" {
  source = "git::https://github.com/guhasourav1990-art/terraform-modules.git//modules/aws/kubernetes-cluster?ref=v0.2.0"

  name               = var.name
  environment        = var.environment
  private_subnet_ids = var.private_subnet_ids
  kubernetes_version = var.kubernetes_version
  node_min           = var.node_min
  node_max           = var.node_max
  node_desired       = var.node_desired
  tags               = local.tags
}

# One call per product. Repository names are <product>/<service> in every environment, so a promotion
# can copy an image by name from the dev registry to stage and then prod.
module "registry" {
  source   = "git::https://github.com/guhasourav1990-art/terraform-modules.git//modules/aws/container-registry?ref=v0.2.0"
  for_each = var.image_repositories

  name                        = each.key
  environment                 = var.environment
  repositories                = each.value
  include_environment_in_name = false
  tags                        = merge(local.tags, { product = each.key })
}

module "secrets" {
  source = "git::https://github.com/guhasourav1990-art/terraform-modules.git//modules/aws/secrets?ref=v0.2.0"

  name         = var.name
  environment  = var.environment
  secret_names = var.secret_names
  tags         = local.tags
}

module "pipeline_identity" {
  source = "git::https://github.com/guhasourav1990-art/terraform-modules.git//modules/aws/identity-federation?ref=v0.2.0"

  name             = var.name
  environment      = var.environment
  allowed_subjects = var.pipeline_subjects
  tags             = local.tags
}
