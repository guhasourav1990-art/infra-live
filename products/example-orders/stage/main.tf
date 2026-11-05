terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }

  # Remote state: values are supplied at init time, never committed.
  backend "s3" {}
}

provider "aws" {
  region = "us-east-1"
}

module "product" {
  source = "../../../stacks/product"

  name        = "orders"
  environment = "stage"
  name_suffix = "example"

  # Copy these three values from the platform stack outputs for this environment.
  vpc_id                 = "vpc-0123456789abcdef0"
  private_subnet_ids     = ["subnet-aaaa1111", "subnet-bbbb2222"]
  app_security_group_ids = []

  image_names       = ["api", "worker"]
  db_instance_class = "db.t4g.small"
  tags              = { team = "orders", cost-center = "orders-stage" }
}

output "database_endpoint" {
  value = module.product.database_endpoint
}

output "queue_url" {
  value = module.product.queue_url
}
