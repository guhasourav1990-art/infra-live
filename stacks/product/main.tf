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
  tags = merge(var.tags, { managed-by = "terraform", environment = var.environment, product = var.name })
}

module "registry" {
  source = "../../../Sourabh_tf/modules/aws/container-registry"

  name         = var.name
  environment  = var.environment
  repositories = var.image_names
  tags         = local.tags
}

module "storage" {
  source = "../../../Sourabh_tf/modules/aws/object-storage"

  name          = var.name
  environment   = var.environment
  name_suffix   = var.name_suffix
  force_destroy = var.environment == "dev"
  tags          = local.tags
}

module "queue" {
  source = "../../../Sourabh_tf/modules/aws/queue"

  name        = var.name
  environment = var.environment
  tags        = local.tags
}

module "database" {
  source = "../../../Sourabh_tf/modules/aws/database"

  name                       = var.name
  environment                = var.environment
  vpc_id                     = var.vpc_id
  subnet_ids                 = var.private_subnet_ids
  allowed_security_group_ids = var.app_security_group_ids
  instance_class             = var.db_instance_class
  multi_az                   = var.environment == "prod"
  deletion_protection        = var.environment == "prod"
  backup_retention_days      = var.environment == "prod" ? 14 : 7
  tags                       = local.tags
}
