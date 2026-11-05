terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }

  backend "s3" {}
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      environment = "stage"
      managed-by  = "terraform"
    }
  }
}

module "platform" {
  source = "../../stacks/platform"

  name               = "demo"
  environment        = "stage"
  cidr               = "10.20.0.0/16"
  zone_count         = 2
  kubernetes_version = "1.31"
  node_min           = 2
  node_max           = 4
  node_desired       = 2
  secret_names       = ["db-password", "api-token"]
  pipeline_subjects  = ["repo:example-org/infra-live:environment:stage"]
  tags               = { team = "platform", cost-center = "platform-stage" }
}

output "cluster_name" {
  value = module.platform.cluster_name
}
