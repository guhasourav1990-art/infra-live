terraform {
  required_version = ">= 1.6"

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

module "network" {
  source = "../../../terraform-modules/modules/aws/network"

  name        = var.name
  environment = var.environment
  cidr        = var.cidr
  zone_count  = var.zone_count
  tags        = local.tags
}

module "cluster" {
  source = "../../../terraform-modules/modules/aws/kubernetes-cluster"

  name               = var.name
  environment        = var.environment
  private_subnet_ids = module.network.private_subnet_ids
  kubernetes_version = var.kubernetes_version
  node_min           = var.node_min
  node_max           = var.node_max
  node_desired       = var.node_desired
  tags               = local.tags
}

module "secrets" {
  source = "../../../terraform-modules/modules/aws/secrets"

  name         = var.name
  environment  = var.environment
  secret_names = var.secret_names
  tags         = local.tags
}

module "pipeline_identity" {
  source = "../../../terraform-modules/modules/aws/identity-federation"

  name             = var.name
  environment      = var.environment
  allowed_subjects = var.pipeline_subjects
  tags             = local.tags
}
